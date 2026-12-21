from typing import Literal

from pydantic import BaseModel, Field


TransportType = Literal["anbessa", "minibus"]
Preference = Literal["cheapest", "fewestStops", "none"]


class StopResponse(BaseModel):
    id: str
    name: str
    latitude: float
    longitude: float
    isPopular: bool


class RouteSummaryResponse(BaseModel):
    id: str
    name: str
    type: TransportType
    stopIds: list[str]


class FareResponse(BaseModel):
    routeId: str
    fromStopId: str
    toStopId: str
    amountEtb: float
    checkedOn: str


class RouteStopResponse(StopResponse):
    position: int


class RouteDetailResponse(BaseModel):
    id: str
    name: str
    type: TransportType
    stops: list[RouteStopResponse]
    fares: list[FareResponse]


class RouteListResponse(BaseModel):
    items: list[RouteSummaryResponse]


class StopListResponse(BaseModel):
    items: list[StopResponse]


class SuggestionOption(BaseModel):
    routeId: str
    name: str = Field(min_length=1)
    type: TransportType
    stopCount: int = Field(ge=1)
    fareEtb: float = Field(gt=0)


class SuggestionRequest(BaseModel):
    fromName: str = Field(min_length=1)
    toName: str = Field(min_length=1)
    preference: Preference
    options: list[SuggestionOption] = Field(min_length=1)


class SuggestionResponse(BaseModel):
    # Matches the existing M1 Suggestion model: routeId + reason.
    routeId: str
    reason: str
