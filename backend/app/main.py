import asyncio
import logging

from fastapi import Depends, FastAPI, HTTPException, Query, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware

from .data import FARES, ROUTES, STOPS, ROUTE_POSITIONS
from .ai_limits import AiRequestLimits
from .config import cors_settings
from .hosted_ai import (
    AiFailure, HostedRequest, HostedResponse, RecommendationProvider,
    candidates, get_provider, validate_decision,
)
from .schemas import (
    RouteDetailResponse,
    RouteListResponse,
    RouteStopResponse,
    StopListResponse,
    SuggestionRequest,
    SuggestionResponse,
)

app = FastAPI(
    title="Bus Route Helper API",
    version="1.0.0",
    description="REST API for route, stop, fare, and M2 suggestion data.",
)

app.add_middleware(AiRequestLimits)

allowed_origins, origin_regex = cors_settings()
app.add_middleware(
    CORSMiddleware,
    allow_origins=allowed_origins,
    allow_origin_regex=origin_regex,
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["Accept", "Content-Type"],
)


def error_body(code: str, message: str, errors: list | None = None) -> dict:
    detail = {"code": code, "message": message}
    if errors is not None:
        detail["errors"] = errors
    return {"detail": detail}


@app.exception_handler(HTTPException)
async def http_error_handler(request: Request, exc: HTTPException):
    detail = exc.detail
    if isinstance(detail, dict) and "code" in detail and "message" in detail:
        body = {"detail": detail}
    else:
        body = error_body("http_error", str(detail))
    return JSONResponse(status_code=exc.status_code, content=body)


@app.exception_handler(RequestValidationError)
async def validation_error_handler(request: Request, exc: RequestValidationError):
    errors = [
        {"location": error["loc"], "message": error["msg"]}
        for error in exc.errors()
    ]
    return JSONResponse(
        status_code=422,
        content=error_body("validation_error", "The request data is invalid.", errors),
    )


@app.exception_handler(Exception)
async def unexpected_error_handler(request: Request, exc: Exception):
    return JSONResponse(
        status_code=500,
        content=error_body("internal_server_error", "An unexpected server error occurred."),
    )


@app.get("/routes", response_model=RouteListResponse)
def get_routes():
    """Return route summaries and ordered stop IDs."""
    return {"items": ROUTES}


@app.get("/routes/{route_id}", response_model=RouteDetailResponse)
def get_route(route_id: str):
    """Return one route with its ordered stops and associated fares."""
    route = next((item for item in ROUTES if item["id"] == route_id), None)
    if route is None:
        raise HTTPException(
            status_code=404,
            detail={
                "code": "route_not_found",
                "message": "The requested route was not found.",
            },
        )

    stops_by_id = {stop["id"]: stop for stop in STOPS}
    route_stops = []
    for position, stop_id in zip(ROUTE_POSITIONS[route_id], route["stopIds"]):
        stop = stops_by_id.get(stop_id)
        if stop is None:
            # This indicates broken server-side sample data, not a user error.
            raise HTTPException(
                status_code=500,
                detail={
                    "code": "route_data_inconsistent",
                    "message": "The route references a stop that does not exist.",
                },
            )
        route_stops.append(RouteStopResponse(**stop, position=position))

    route_fares = [
        {
            "routeId": fare["routeId"],
            "fromStopId": fare["fromStopId"],
            "toStopId": fare["toStopId"],
            "amountEtb": fare["amountEtb"],
            "checkedOn": fare["checkedOn"],
        }
        for fare in FARES
        if fare["routeId"] == route_id
    ]

    return {
        "id": route["id"],
        "name": route["name"],
        "type": route["type"],
        "stops": route_stops,
        "fares": route_fares,
    }


@app.get("/stops", response_model=StopListResponse)
def search_stops(query: str = Query(default="")):
    """Search stop names; blank query returns all stops, as in M1."""
    normalized_query = query.strip().casefold()
    matches = [
        stop for stop in STOPS
        if normalized_query in stop["name"].casefold()
    ]
    return {"items": matches}


def format_etb(value: float) -> str:
    return str(int(value)) if value.is_integer() else str(value)


def choose_suggestion(request: SuggestionRequest) -> tuple[object, str]:
    options = request.options

    if request.preference == "none":
        selected = options[0]
        reason = (
            f"{selected.name} is a good option from "
            f"{request.fromName} to {request.toName}."
        )
        return selected, reason

    if request.preference == "cheapest":
        ordered = sorted(options, key=lambda option: (option.fareEtb, option.stopCount))
        selected = ordered[0]
        second = ordered[1] if len(ordered) > 1 else None
        if second is None or selected.fareEtb < second.fareEtb:
            reason = (
                f"{selected.name} has the lowest fare "
                f"(ETB {format_etb(selected.fareEtb)})."
            )
        elif selected.stopCount < second.stopCount:
            reason = (
                f"The fares are the same (ETB {format_etb(selected.fareEtb)}), "
                f"but {selected.name} has fewer stops ({selected.stopCount})."
            )
        else:
            reason = (
                "The options have the same fare and the same number of stops, "
                f"so {selected.name} is as good as the others."
            )
        return selected, reason

    # fewestStops: if stop counts tie, use the lower fare as the tie-breaker.
    ordered = sorted(options, key=lambda option: (option.stopCount, option.fareEtb))
    selected = ordered[0]
    second = ordered[1] if len(ordered) > 1 else None
    if second is None or selected.stopCount < second.stopCount:
        reason = f"{selected.name} has the fewest stops ({selected.stopCount})."
    elif selected.fareEtb < second.fareEtb:
        reason = (
            f"Both options have the same number of stops ({selected.stopCount}). "
            f"{selected.name} has the lower fare (ETB {format_etb(selected.fareEtb)})."
        )
    else:
        reason = (
            "The options have the same number of stops and the same fare, "
            f"so {selected.name} is as good as the others."
        )
    return selected, reason


@app.post("/suggestion", response_model=SuggestionResponse)
def get_suggestion(request: SuggestionRequest):
    """Suggest only options with a fare recorded for the supplied route."""
    fares = {fare["routeId"]: fare["amountEtb"] for fare in FARES}
    types = {route["id"]: route["type"] for route in ROUTES}
    if any(fares.get(option.routeId) != option.fareEtb
           or types.get(option.routeId) != option.type for option in request.options):
        raise HTTPException(
            status_code=422,
            detail={"code": "fare_mismatch",
                    "message": "An option does not match a confirmed route fare."},
        )
    selected, reason = choose_suggestion(request)
    # M1's Suggestion model contains routeId and reason; do not add routeName.
    return {"routeId": selected.routeId, "reason": reason}


@app.post("/ai/suggestion", response_model=HostedResponse)
async def hosted_suggestion(
    request: HostedRequest,
    provider: RecommendationProvider = Depends(get_provider),
):
    try:
        options = candidates(request)
        decision = await asyncio.wait_for(
            provider.recommend(options, request.preference), timeout=20)
        return validate_decision(decision, options, request.preference)
    except asyncio.TimeoutError:
        raise HTTPException(status_code=504, detail={
            "code": "provider_timeout", "message": "AI suggestion timed out."
        }) from None
    except AiFailure as exc:
        logging.getLogger(__name__).warning("AI request rejected: %s", exc.code)
        raise HTTPException(status_code=exc.status, detail={
            "code": exc.code, "message": "AI suggestion is unavailable for this request."
        }) from None
    except Exception:
        logging.getLogger(__name__).warning("AI request failed")
        raise HTTPException(status_code=502, detail={
            "code": "invalid_provider_response", "message": "AI suggestion is unavailable."
        }) from None
