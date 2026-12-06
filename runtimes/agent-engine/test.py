"""Sends one test query to the agent deployed on Agent Engine.

Called by test.sh, which supplies the resource name as argv[1]. You can also
run this directly:

    python3 test.py projects/123/locations/europe-west1/reasoningEngines/456

SDK freshness note: this script uses the module-level `agent_engines.get()` +
`async_stream_query()`, which still works. Newer Vertex AI SDK examples
instead instantiate a client and call the method on it:

    client = vertexai.Client(project=PROJECT_ID, location=LOCATION)
    agent = client.agent_engines.get(name=resource_name)
    for chunk in agent.stream_query(message=question, user_id=user_id):
        print(chunk, end="", flush=True)

Both patterns are valid today; see
https://docs.cloud.google.com/agent-builder/agent-engine/use/adk for the
current reference.
"""

import asyncio
import os
import sys

import vertexai
from vertexai import agent_engines


async def main() -> None:
    if len(sys.argv) != 2:
        sys.exit("Usage: test.py <reasoning-engine-resource-name>")

    resource_name = sys.argv[1]
    project = os.environ["PROJECT_ID"]
    region = os.environ["REGION"]

    vertexai.init(project=project, location=region)

    print(f"Connecting to {resource_name} ...")
    remote_agent = agent_engines.get(resource_name)

    question = "What's the weather like in Sydney, and what time is it there?"
    print(f"\n> {question}\n")

    async for event in remote_agent.async_stream_query(
        user_id="demo-user",
        message=question,
    ):
        # Each event may contain multiple content parts; print any text ones.
        content = event.get("content", {})
        for part in content.get("parts", []):
            if "text" in part:
                print(part["text"])


if __name__ == "__main__":
    asyncio.run(main())
