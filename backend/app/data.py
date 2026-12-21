# The API uses the same route IDs, stop IDs, route order, and fares
# as the Flutter sample data. Keep these values synchronized with
# lib/features/routes/data/sample_data.dart.

STOPS = [
    {"id": "mexico", "name": "Mexico Station", "latitude": 9.00417, "longitude": 38.753251, "isPopular": True},
    {"id": "legehar", "name": "Legehar", "latitude": 9.01165, "longitude": 38.75310, "isPopular": False},
    {"id": "mazoria", "name": "22 Mazoria", "latitude": 9.01599, "longitude": 38.78894, "isPopular": False},
    {"id": "piassa", "name": "Piassa", "latitude": 9.0337, "longitude": 38.7548, "isPopular": True},
    {"id": "kilo4", "name": "4 Kilo", "latitude": 9.0329, "longitude": 38.7634, "isPopular": False},
    {"id": "kebena", "name": "Kebena", "latitude": 9.0406, "longitude": 38.7763, "isPopular": False},
    {"id": "megenagna", "name": "Megenagna", "latitude": 9.0196, "longitude": 38.8017, "isPopular": True},
    {"id": "estifanos", "name": "Estifanos", "latitude": 9.0122, "longitude": 38.7636, "isPopular": False},
    {"id": "dembel", "name": "Dembel City Center", "latitude": 9.0047, "longitude": 38.7669, "isPopular": False},
    {"id": "bole", "name": "Bole", "latitude": 9.0024, "longitude": 38.7999, "isPopular": True},
    {"id": "gurd_shola", "name": "Gurd Shola", "latitude": 9.0178, "longitude": 38.8160, "isPopular": False},
    {"id": "civil_service", "name": "Ethiopian Civil Service University", "latitude": 9.0231, "longitude": 38.8322, "isPopular": False},
    {"id": "ayat", "name": "Ayat", "latitude": 9.034573, "longitude": 38.846056, "isPopular": True},
    {"id": "tor_hayloch", "name": "Tor Hayloch", "latitude": 9.0115, "longitude": 38.7241, "isPopular": False},
    {"id": "total3_mazoria", "name": "Total 3 Mazoria", "latitude": 8.9927, "longitude": 38.7172, "isPopular": False},
    {"id": "sarbet", "name": "Sarbet", "latitude": 8.9954, "longitude": 38.7377, "isPopular": False},
    {"id": "bisrate_gebriel", "name": "Bisrate Gebriel", "latitude": 8.9919, "longitude": 38.7264, "isPopular": False},
    {"id": "ayertena", "name": "Ayertena", "latitude": 8.983575, "longitude": 38.697148, "isPopular": True},
]

# Each route stores its ordered stop IDs. The order is important:
# do not sort these IDs alphabetically.
ROUTES = [
    {"id": "r1", "name": "Mexico – Megenagna (Anbessa)", "type": "anbessa", "stopIds": ["mexico", "legehar", "mazoria", "megenagna"]},
    {"id": "r2", "name": "Piassa – Megenagna (Anbessa)", "type": "anbessa", "stopIds": ["piassa", "kilo4", "kebena", "megenagna"]},
    {"id": "r3", "name": "Mexico – Bole (Anbessa)", "type": "anbessa", "stopIds": ["mexico", "estifanos", "dembel", "bole"]},
    {"id": "r4", "name": "Megenagna – Ayat (Anbessa)", "type": "anbessa", "stopIds": ["megenagna", "gurd_shola", "civil_service", "ayat"]},
    {"id": "r5", "name": "Mexico – Ayertena (via Tor Hayloch) (Anbessa)", "type": "anbessa", "stopIds": ["mexico", "tor_hayloch", "total3_mazoria", "ayertena"]},
    {"id": "r6", "name": "Mexico – Ayertena (via Sarbet) (Anbessa)", "type": "anbessa", "stopIds": ["mexico", "sarbet", "bisrate_gebriel", "total3_mazoria", "ayertena"]},
    {"id": "r7", "name": "Mexico – Megenagna (Minibus)", "type": "minibus", "stopIds": ["mexico", "legehar", "mazoria", "megenagna"]},
    {"id": "r8", "name": "Piassa – Megenagna (Minibus)", "type": "minibus", "stopIds": ["piassa", "kilo4", "kebena", "megenagna"]},
    {"id": "r9", "name": "Mexico – Bole (Minibus)", "type": "minibus", "stopIds": ["mexico", "estifanos", "dembel", "bole"]},
    {"id": "r10", "name": "Megenagna – Ayat (Minibus)", "type": "minibus", "stopIds": ["megenagna", "gurd_shola", "civil_service", "ayat"]},
    {"id": "r11", "name": "Mexico – Ayertena (via Tor Hayloch) (Minibus)", "type": "minibus", "stopIds": ["mexico", "tor_hayloch", "total3_mazoria", "ayertena"]},
    {"id": "r12", "name": "Mexico – Ayertena (via Sarbet) (Minibus)", "type": "minibus", "stopIds": ["mexico", "sarbet", "bisrate_gebriel", "total3_mazoria", "ayertena"]},
]

FARES = [
    {"routeId": "r1", "fromStopId": "mexico", "toStopId": "megenagna", "amountEtb": 20, "checkedOn": "2026-11-26"},
    {"routeId": "r2", "fromStopId": "piassa", "toStopId": "megenagna", "amountEtb": 20, "checkedOn": "2026-11-26"},
    {"routeId": "r3", "fromStopId": "mexico", "toStopId": "bole", "amountEtb": 15, "checkedOn": "2026-11-26"},
    {"routeId": "r4", "fromStopId": "megenagna", "toStopId": "ayat", "amountEtb": 20, "checkedOn": "2026-11-26"},
    {"routeId": "r5", "fromStopId": "mexico", "toStopId": "ayertena", "amountEtb": 20, "checkedOn": "2026-11-26"},
    {"routeId": "r6", "fromStopId": "mexico", "toStopId": "ayertena", "amountEtb": 25, "checkedOn": "2026-11-26"},
    {"routeId": "r7", "fromStopId": "mexico", "toStopId": "megenagna", "amountEtb": 30, "checkedOn": "2026-11-26"},
    {"routeId": "r8", "fromStopId": "piassa", "toStopId": "megenagna", "amountEtb": 40, "checkedOn": "2026-11-26"},
    {"routeId": "r9", "fromStopId": "mexico", "toStopId": "bole", "amountEtb": 30, "checkedOn": "2026-11-26"},
    {"routeId": "r10", "fromStopId": "megenagna", "toStopId": "ayat", "amountEtb": 40, "checkedOn": "2026-11-26"},
    {"routeId": "r11", "fromStopId": "mexico", "toStopId": "ayertena", "amountEtb": 40, "checkedOn": "2026-11-26"},
    {"routeId": "r12", "fromStopId": "mexico", "toStopId": "ayertena", "amountEtb": 50, "checkedOn": "2026-11-26"},
]
