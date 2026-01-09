from azure.identity import DefaultAzureCredential
from datetime import datetime, timezone
import json


def _get_token(scope='https://monitor.azure.com/.default') -> str:
    credential = DefaultAzureCredential()
    token = credential.get_token(scope)
    return token.token


def _format_record(record, extras, ignore_keys):
    data = {}
    for attr, val in record.__dict__.items():
        if attr in ignore_keys or attr.startswith('_'):
            continue

        data[attr] = val

    data.update(extras)
    return json.dumps([data])


site_configuration = {
    'systems': [
        {
            'name': 'example',
            'descr': 'example system',
            'hostnames': ['dubsl'],
            'partitions': [
                {
                    'name': 'default',
                    'descr': 'Example partition',
                    'scheduler': 'local',
                    'launcher': 'local',
                    'environs': ['perf']
                }
            ]
        },
    ],
    'environments': [
        {
            'name': 'perf',
            'features': ['ior']
        },
    ],
    'logging': [
        {
            'perflog_multiline': True,
            'handlers_perflog': [
                {
                    'type': 'httpjson',
                    'url': '{your_azure_log_analytics_endpoint}',
                    'level': 'info',
                    'debug': False,
                    'extra_headers': {'Authorization': f'Bearer {_get_token()}'},
                    'extras': {
                        'TimeGenerated': f'{datetime.now(timezone.utc).isoformat()}',
                        'facility': 'reframe',
                        'reframe_azure_data_version': '1.0',
                    },
                    'ignore_keys': ['check_perfvalues'],
                    'json_formatter': _format_record
                }
            ]
        }
    ]
}