"""Trip Concierge Agent.

A small ADK (Agent Development Kit) agent used to demonstrate deploying the
*exact same* agent code to three different Google Cloud runtimes:

  1. Vertex AI Agent Engine (Agent Runtime) -- fully managed, no containers
  2. Cloud Run                               -- our own container, serverless
  3. GKE (Agent Sandbox)                     -- our own container, Kubernetes-native

The agent itself is intentionally simple: it answers questions about the
current weather and local time in a handful of cities, using mock weather
data (no external API key required) and real timezone math for the clock.
This keeps the article's focus on *how the agent is deployed*, not on the
agent's own logic.
"""

import datetime
from zoneinfo import ZoneInfo

from google.adk.agents import Agent

# City -> (mock condition, mock temperature in Celsius, IANA timezone name).
# Mock weather keeps the demo runnable by anyone, with no external API key
# and no risk of hitting a rate limit while a reader is following along.
_CITY_DATA = {
    "new york": ("Partly cloudy", 18, "America/New_York"),
    "london": ("Light rain", 12, "Europe/London"),
    "tokyo": ("Clear skies", 22, "Asia/Tokyo"),
    "stockholm": ("Overcast", 6, "Europe/Stockholm"),
    "sydney": ("Sunny", 25, "Australia/Sydney"),
}

_SUPPORTED_CITIES = ", ".join(name.title() for name in _CITY_DATA)


def get_weather(city: str) -> dict:
    """Retrieves the current (mock) weather report for a supported city.

    Args:
        city: The name of the city to look up, e.g. "Tokyo".

    Returns:
        dict: On success, {"status": "success", "report": <human readable
        weather summary>}. On failure, {"status": "error", "error_message":
        <reason>}.
    """
    key = city.strip().lower()
    if key not in _CITY_DATA:
        return {
            "status": "error",
            "error_message": (
                f"No weather data available for '{city}'. Supported cities: "
                f"{_SUPPORTED_CITIES}."
            ),
        }
    condition, temperature_c, _ = _CITY_DATA[key]
    return {
        "status": "success",
        "report": (
            f"The weather in {city.title()} is {condition.lower()} at "
            f"{temperature_c}°C."
        ),
    }


def get_local_time(city: str) -> dict:
    """Returns the current local time for a supported city.

    Args:
        city: The name of the city to look up, e.g. "Tokyo".

    Returns:
        dict: On success, {"status": "success", "report": <human readable
        time summary>}. On failure, {"status": "error", "error_message":
        <reason>}.
    """
    key = city.strip().lower()
    if key not in _CITY_DATA:
        return {
            "status": "error",
            "error_message": (
                f"No timezone data available for '{city}'. Supported cities: "
                f"{_SUPPORTED_CITIES}."
            ),
        }
    _, _, tz_name = _CITY_DATA[key]
    now = datetime.datetime.now(ZoneInfo(tz_name))
    return {
        "status": "success",
        "report": (
            f"The current local time in {city.title()} is "
            f"{now.strftime('%Y-%m-%d %H:%M:%S %Z')}."
        ),
    }


root_agent = Agent(
    name="trip_concierge_agent",
    model="gemini-2.5-flash",
    description=(
        "A trip-planning concierge that reports the current weather and "
        "local time for a handful of cities, and suggests one practical "
        "activity based on the conditions."
    ),
    instruction=(
        "You are a friendly trip-planning concierge. Use the get_weather "
        "and get_local_time tools to answer questions about supported "
        "cities. When you report the weather, also suggest one practical "
        "activity that fits the conditions (e.g. suggest an indoor museum "
        "on a rainy day, or a park walk on a sunny one). "
        f"The supported cities are: {_SUPPORTED_CITIES}. If someone asks "
        "about a city that isn't supported, apologize and list the "
        "supported cities instead of guessing."
    ),
    tools=[get_weather, get_local_time],
)
