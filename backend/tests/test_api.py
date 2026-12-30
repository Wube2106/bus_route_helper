from pathlib import Path

from fastapi.testclient import TestClient

from backend.app.data import FARES, ROUTES, STOPS
from backend.app.main import app

client = TestClient(app)


def test_gtfs_data_matches_source_and_api():
    import json

    source = Path(__file__).resolve().parents[2] / "assets/data/addismap_selected_routes.json"
    corridors = json.loads(source.read_text(encoding="utf-8"))["routes"]
    expected_stops = {}
    expected_routes = {}
    for corridor in corridors:
        ordered = sorted(corridor["stops"], key=lambda stop: stop["stop_sequence"])
        for stop in ordered:
            expected_stops[stop["stop_id"]] = {
                "id": stop["stop_id"], "name": stop["name"],
                "latitude": stop["latitude"], "longitude": stop["longitude"],
                "isPopular": False,
            }
        for transport in ("anbessa", "minibus"):
            route_id = f"{transport}_{corridor['id']}"
            expected_routes[route_id] = (
                {"id": route_id, "name": f"{corridor['journey']} ({corridor['route_short_name']})",
                 "type": transport, "stopIds": [stop["stop_id"] for stop in ordered]},
                [stop["stop_sequence"] for stop in ordered],
            )

    stops = client.get("/stops").json()["items"]
    routes = client.get("/routes").json()["items"]
    assert len(corridors) == 8
    assert sum(len(c["stops"]) for c in corridors) == 57
    assert len(stops) == len(expected_stops) == 52
    assert {s["id"]: s for s in stops} == expected_stops
    assert len(routes) == len(expected_routes) == 16
    assert sum(len(r["stopIds"]) for r in routes) == 114
    for route in routes:
        expected, positions = expected_routes[route["id"]]
        assert route == expected
        response = client.get(f"/routes/{route['id']}")
        assert response.status_code == 200
        detail = response.json()
        assert [s["id"] for s in detail["stops"]] == expected["stopIds"]
        assert [s["position"] for s in detail["stops"]] == positions
        assert [{k: v for k, v in s.items() if k != "position"} for s in detail["stops"]] == [
            expected_stops[stop_id] for stop_id in expected["stopIds"]
        ]
        from backend.app.data import FARES
        assert detail["fares"] == [f for f in FARES if f["routeId"] == route["id"]]


def test_confirmed_fare_amounts_and_stop_pairs():
    from backend.app.data import FARES

    amounts = {
        "gtfs_15912956": (15, 30), "gtfs_10466290": (20, 40),
        "gtfs_10534848": (20, 40), "gtfs_16815552": (15, 30),
        "gtfs_15910286": (20, 40), "gtfs_15877451": (25, 50),
        "gtfs_16088619": (15, 30), "gtfs_15902171": (15, 20),
    }
    by_id = {f["routeId"]: f for f in FARES}
    assert len(by_id) == len(FARES) == 16
    for corridor, pair in amounts.items():
        for kind, amount in zip(("anbessa", "minibus"), pair):
            fare = by_id[f"{kind}_{corridor}"]
            assert fare["amountEtb"] == amount
            if corridor == "gtfs_15902171":
                assert fare["fromStopId"] == "node/10766121866"
                assert fare["toStopId"] == "node/10925096459"


def test_unknown_route_returns_consistent_404():
    response = client.get("/routes/unknown")
    assert response.status_code == 404
    assert response.json()["detail"]["code"] == "route_not_found"


def test_stop_search_is_case_insensitive():
    response = client.get("/stops", params={"query": "mExIcO"})
    assert response.status_code == 200
    assert response.json()["items"]
    assert all("mexico" in s["name"].casefold() for s in response.json()["items"])


def test_empty_stop_search_returns_all_stops():
    response = client.get("/stops", params={"query": "  "})
    assert response.status_code == 200
    assert len(response.json()["items"]) == 52


def suggestion_payload(preference="cheapest"):
    return {
        "fromName": "Mexico Station",
        "toName": "Megenagna",
        "preference": preference,
        "options": [
            {
                "routeId": "anbessa_gtfs_10466290",
                "name": "Mexico – Megenagna (Anbessa)",
                "type": "anbessa",
                "stopCount": 8,
                "fareEtb": 20,
            },
            {
                "routeId": "minibus_gtfs_10466290",
                "name": "Mexico – Megenagna (Minibus)",
                "type": "minibus",
                "stopCount": 8,
                "fareEtb": 40,
            },
        ],
    }


def test_suggestion_cheapest_selects_lower_fare():
    response = client.post("/suggestion", json=suggestion_payload("cheapest"))

    assert response.status_code == 200
    assert response.json()["routeId"] == "anbessa_gtfs_10466290"
    assert "lowest fare" in response.json()["reason"]
    assert "routeName" not in response.json()  # Matches M1 Suggestion model.


def test_suggestion_fewest_stops_breaks_tie_using_lower_fare():
    response = client.post("/suggestion", json=suggestion_payload("fewestStops"))

    assert response.status_code == 200
    assert response.json()["routeId"] == "anbessa_gtfs_10466290"
    assert "same number of stops" in response.json()["reason"]


def test_suggestion_none_returns_first_option():
    response = client.post("/suggestion", json=suggestion_payload("none"))

    assert response.status_code == 200
    assert response.json()["routeId"] == "anbessa_gtfs_10466290"


def test_invalid_preference_returns_consistent_422():
    response = client.post("/suggestion", json=suggestion_payload("unknown"))

    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "validation_error"
    assert response.json()["detail"]["errors"]


def test_suggestion_rejects_unconfirmed_fare_or_transport():
    payload = suggestion_payload()
    payload["options"][0]["fareEtb"] = 1
    response = client.post("/suggestion", json=payload)
    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "fare_mismatch"
    payload = suggestion_payload()
    payload["options"][0]["type"] = "minibus"
    assert client.post("/suggestion", json=payload).status_code == 422


def test_empty_options_returns_consistent_422():
    payload = suggestion_payload()
    payload["options"] = []
    response = client.post("/suggestion", json=payload)

    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "validation_error"


def test_missing_suggestion_field_returns_consistent_422():
    payload = suggestion_payload()
    del payload["fromName"]
    response = client.post("/suggestion", json=payload)

    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "validation_error"
