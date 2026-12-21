from fastapi.testclient import TestClient

from backend.app.data import FARES, ROUTES, STOPS
from backend.app.main import app

client = TestClient(app)


def test_sample_data_has_unique_ids_and_valid_references():
    stop_ids = [stop["id"] for stop in STOPS]
    route_ids = [route["id"] for route in ROUTES]

    assert len(stop_ids) == 18
    assert len(set(stop_ids)) == len(stop_ids)
    assert len(route_ids) == 12
    assert len(set(route_ids)) == len(route_ids)
    assert len(FARES) == 12

    stop_id_set = set(stop_ids)
    route_id_set = set(route_ids)
    for route in ROUTES:
        assert route["type"] in {"anbessa", "minibus"}
        assert route["stopIds"]
        assert all(stop_id in stop_id_set for stop_id in route["stopIds"])

    for fare in FARES:
        assert fare["routeId"] in route_id_set
        assert fare["fromStopId"] in stop_id_set
        assert fare["toStopId"] in stop_id_set
        route = next(route for route in ROUTES if route["id"] == fare["routeId"])
        assert route["stopIds"].index(fare["fromStopId"]) < route["stopIds"].index(fare["toStopId"])
        assert fare["amountEtb"] > 0
        assert fare["checkedOn"] == "2026-11-26"


def test_get_routes_returns_all_routes_and_ordered_stop_ids():
    response = client.get("/routes")

    assert response.status_code == 200
    items = response.json()["items"]
    assert len(items) == 12
    assert items[0]["stopIds"] == ["mexico", "legehar", "mazoria", "megenagna"]
    assert items[11]["stopIds"] == [
        "mexico", "sarbet", "bisrate_gebriel", "total3_mazoria", "ayertena"
    ]


def test_get_route_returns_ordered_stops_and_its_fare():
    response = client.get("/routes/r1")

    assert response.status_code == 200
    data = response.json()
    assert data["id"] == "r1"
    assert [stop["id"] for stop in data["stops"]] == [
        "mexico", "legehar", "mazoria", "megenagna"
    ]
    assert [stop["position"] for stop in data["stops"]] == [0, 1, 2, 3]
    assert data["fares"] == [{
        "routeId": "r1",
        "fromStopId": "mexico",
        "toStopId": "megenagna",
        "amountEtb": 20.0,
        "checkedOn": "2026-11-26",
    }]


def test_unknown_route_returns_consistent_404():
    response = client.get("/routes/unknown")

    assert response.status_code == 404
    assert response.json()["detail"]["code"] == "route_not_found"
    assert "message" in response.json()["detail"]


def test_stop_search_is_case_insensitive():
    response = client.get("/stops", params={"query": "MEX"})

    assert response.status_code == 200
    assert response.json()["items"][0]["id"] == "mexico"


def test_empty_stop_search_returns_all_stops():
    response = client.get("/stops")

    assert response.status_code == 200
    assert len(response.json()["items"]) == 18


def suggestion_payload(preference="cheapest"):
    return {
        "fromName": "Mexico Station",
        "toName": "Megenagna",
        "preference": preference,
        "options": [
            {
                "routeId": "r1",
                "name": "Mexico – Megenagna (Anbessa)",
                "type": "anbessa",
                "stopCount": 4,
                "fareEtb": 20,
            },
            {
                "routeId": "r7",
                "name": "Mexico – Megenagna (Minibus)",
                "type": "minibus",
                "stopCount": 4,
                "fareEtb": 30,
            },
        ],
    }


def test_suggestion_cheapest_selects_lower_fare():
    response = client.post("/suggestion", json=suggestion_payload("cheapest"))

    assert response.status_code == 200
    assert response.json()["routeId"] == "r1"
    assert "lowest fare" in response.json()["reason"]
    assert "routeName" not in response.json()  # Matches M1 Suggestion model.


def test_suggestion_fewest_stops_breaks_tie_using_lower_fare():
    response = client.post("/suggestion", json=suggestion_payload("fewestStops"))

    assert response.status_code == 200
    assert response.json()["routeId"] == "r1"
    assert "same number of stops" in response.json()["reason"]


def test_suggestion_none_returns_first_option():
    response = client.post("/suggestion", json=suggestion_payload("none"))

    assert response.status_code == 200
    assert response.json()["routeId"] == "r1"


def test_invalid_preference_returns_consistent_422():
    response = client.post("/suggestion", json=suggestion_payload("unknown"))

    assert response.status_code == 422
    assert response.json()["detail"]["code"] == "validation_error"
    assert response.json()["detail"]["errors"]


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
