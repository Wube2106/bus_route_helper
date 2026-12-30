from .gtfs_data import load_confirmed_fares, load_gtfs_data

STOPS, ROUTES, ROUTE_POSITIONS = load_gtfs_data()
FARES = load_confirmed_fares(ROUTES)
