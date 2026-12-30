"""Build API route and stop records from the Flutter importer's GTFS asset."""

import json
import os
from pathlib import Path


def load_gtfs_data():
    default_path = (
        Path(__file__).resolve().parents[2]
        / "assets" / "data" / "addismap_selected_routes.json"
    )
    path = Path(os.environ.get("GTFS_DATA_PATH", str(default_path)))
    with path.open(encoding="utf-8") as source:
        corridors = json.load(source)["routes"]

    stops = {}
    routes = []
    positions = {}
    for corridor in corridors:
        ordered = sorted(corridor["stops"], key=lambda stop: stop["stop_sequence"])
        for stop in ordered:
            record = {
                "id": stop["stop_id"],
                "name": stop["name"],
                "latitude": stop["latitude"],
                "longitude": stop["longitude"],
                "isPopular": False,
            }
            previous = stops.setdefault(record["id"], record)
            if previous != record:
                raise ValueError(f"Conflicting GTFS stop {record['id']}")
        sequence = [stop["stop_sequence"] for stop in ordered]
        if len(sequence) != len(set(sequence)):
            raise ValueError(f"Duplicate stop sequence in {corridor['id']}")
        for transport in ("anbessa", "minibus"):
            route_id = f"{transport}_{corridor['id']}"
            if route_id in positions:
                raise ValueError(f"Duplicate GTFS route {route_id}")
            routes.append({
                "id": route_id,
                "name": f"{corridor['journey']} ({corridor['route_short_name']})",
                "type": transport,
                "stopIds": [stop["stop_id"] for stop in ordered],
            })
            positions[route_id] = sequence
    # Match the ordering used by Drift's findRoutes.
    routes.sort(key=lambda route: (route["type"], route["id"]))
    return list(stops.values()), routes, positions


def load_confirmed_fares(routes):
    default_path = (
        Path(os.environ.get("GTFS_DATA_PATH", ""))
        if os.environ.get("GTFS_DATA_PATH")
        else Path(__file__).resolve().parents[2]
        / "assets" / "data" / "addismap_selected_routes.json"
    ).with_name("confirmed_route_fares.json")
    path = Path(os.environ.get("FARE_DATA_PATH", str(default_path)))
    with path.open(encoding="utf-8") as source:
        fares = json.load(source)
    route_stops = {
        route["id"]: route["stopIds"]
        for route in routes
    }
    seen = set()
    for fare in fares:
        route_id = fare["routeId"]
        stops = route_stops.get(route_id, [])
        start = stops.index(fare["fromStopId"]) if fare["fromStopId"] in stops else -1
        end = stops.index(fare["toStopId"]) if fare["toStopId"] in stops else -1
        if (route_id in seen
            or start < 0 or end <= start
            or not isinstance(fare["amountEtb"], (int, float))
            or not 0 < fare["amountEtb"] < float("inf")):
            raise ValueError(f"Invalid confirmed fare for {route_id}")
        seen.add(route_id)
    if seen != set(route_stops):
        raise ValueError("Missing confirmed route fares")
    return fares
