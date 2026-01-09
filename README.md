# Reframe Performance Logging in Azure

A quick example of how to run reframe with the performance logs being pushed into Azure Log Analytics, just run the bicep and start testing!

> Reframe-hpc seems to validate the auth at the start of the test rather than at the end, so there is a risk on long running tests that the token will expire, I am currently looking into this.

Deploy the bicep and capture the url from the output

```bash
principal_id=$(az ad signed-in-user show --query id -o tsv)
az deployment group create -n deploy -g my-rg -f main.bicep --parameters="publisher_principalId=${principal_id}" --query properties.outputs.url.value -o tsv
```

Update the `config.py` with the url from the previous step

```
...
    'logging': [
        {
            'perflog_multiline': True,
            'handlers_perflog': [
                {
                    'type': 'httpjson',
                    'url': '{URL_FROM_DEPLOYMENT}',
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
...
```

Run the test

```bash
python3 -m venv .venv
. .venv/bin/activate

python -m pip install -U pip
pip install -r requirements.txt

reframe -v -C config.py -c test.py -r --performance-report
```

## Gotchas 🤦‍♂️

There are several differences between the schemas used by the `Data Collection Rules` resource and the `table` resource within Azure Log Analytics, if any of there miss-align the ingestion will fail during its transformation stage. The two big ones I handle here are `Table Name` and `datetime`

Do not ask me why, but I will be looking into the reasons, but the following work arounds are required:

### Table name work around

- `table resource` expects `TABLENAME_CL` without the `CUSTOM-`
- `data collection rule` expects `CUSTOM-TABLENAME_CL` with the `CUSTOM-`

### Date Time type

- `table resource` expects `dateTime` and yes it is case sensitive
- `data collection rule` expects `datetime`
