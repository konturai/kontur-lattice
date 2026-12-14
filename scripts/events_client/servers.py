import dataclasses
import os


@dataclasses.dataclass
class EventsServers:
    api: str
    auth: str


def _stage(stage: str) -> EventsServers:
    """Endpoints come from the environment (EVENT_API_URL_<STAGE>, EVENT_AUTH_URL_<STAGE>)."""
    suffix = stage.upper()
    return EventsServers(
        api=os.environ.get(f'EVENT_API_URL_{suffix}', 'https://event-api.example.invalid/events/v1'),
        auth=os.environ.get(
            f'EVENT_AUTH_URL_{suffix}',
            'https://auth.example.invalid/realms/example/protocol/openid-connect/token',
        ),
    )


STAGES = {stage: _stage(stage) for stage in ('dev', 'test', 'prod')}
