targetScope = 'resourceGroup'

param location string = resourceGroup().location

@description('The principal ID of the publisher (e.g., a VMSS, Function App identity or User) that will send metrics to the DCR.')
param publisher_principalId string

@allowed([
  'User'
  'ServicePrincipal'
  'Group'
  'ForeignGroup'
  'Device'
])
param publisher_principalType string = 'User'

resource la 'Microsoft.OperationalInsights/workspaces@2025-07-01' = {
  name: 'reframe-logs'
  location: location
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
}

var columns = [
        {
          name: 'taskName'
          type: 'dynamic'
        }
        {
          name: 'check_name'
          type: 'string'
        }
        {
          name: 'check_job_completion_time_unix'
          type: 'real'
        }
        {
          name: 'check_info'
          type: 'string'
        }
        {
          name: 'check_perf_var'
          type: 'dynamic'
        }
        {
          name: 'check_perf_value'
          type: 'dynamic'
        }
        {
          name: 'check_perf_ref'
          type: 'dynamic'
        }
        {
          name: 'check_perf_lower_thres'
          type: 'dynamic'
        }
        {
          name: 'check_perf_upper_thres'
          type: 'dynamic'
        }
        {
          name: 'check_perf_unit'
          type: 'dynamic'
        }
        {
          name: 'check_result'
          type: 'string'
        }
        {
          name: 'hostname'
          type: 'string'
        }
        {
          name: 'osuser'
          type: 'string'
        }
        {
          name: 'osgroup'
          type: 'string'
        }
        {
          name: 'version'
          type: 'string'
        }
        {
          name: 'check_partition'
          type: 'string'
        }
        {
          name: 'check_environ'
          type: 'string'
        }
        {
          name: 'check_fail_phase'
          type: 'dynamic'
        }
        {
          name: 'check_fail_reason'
          type: 'dynamic'
        }
        {
            name: 'check_perf_result'
            type: 'string'
        }
        {
          name: 'check_job_exitcode'
          type: 'int'
        }
        {
          name: 'check_job_nodelist'
          type: 'dynamic'
        }
        {
          name: 'check_job_submit_time'
          type: 'real'
        }
        {
          name: 'check_jobid'
          type: 'string'
        }
        {
          name: 'check_system'
          type: 'string'
        }
        {
          name: 'check_build_locally'
          type: 'boolean'
        }
        {
          name: 'check_build_time_limit'
          type: 'dynamic'
        }
        {
          name: 'check_descr'
          type: 'string'
        }
        {
          name: 'check_display_name'
          type: 'string'
        }
        {
          name: 'check_env_vars'
          type: 'dynamic'
        }
        {
          name: 'check_exclusive_access'
          type: 'boolean'
        }
        {
          name: 'check_executable'
          type: 'string'
        }
        {
          name: 'check_executable_opts'
          type: 'dynamic'
        }
        {
          name: 'check_extra_resources'
          type: 'dynamic'
        }
        {
          name: 'check_hashcode'
          type: 'string'
        }
        {
          name: 'check_keep_files'
          type: 'dynamic'
        }
        {
          name: 'check_local'
          type: 'boolean'
        }
        {
          name: 'check_maintainers'
          type: 'dynamic'
        }
        {
          name: 'check_max_pending_time'
          type: 'dynamic'
        }
        {
          name: 'check_modules'
          type: 'dynamic'
        }
        {
          name: 'check_num_cpus_per_task'
          type: 'dynamic'
        }
        {
          name: 'check_num_gpus_per_node'
          type: 'dynamic'
        }
        {
          name: 'check_num_tasks'
          type: 'int'
        }
        {
          name: 'check_num_tasks_per_core'
          type: 'dynamic'
        }
        {
          name: 'check_num_tasks_per_node'
          type: 'dynamic'
        }
        {
          name: 'check_num_tasks_per_socket'
          type: 'dynamic'
        }
        {
          name: 'check_outputdir'
          type: 'string'
        }
        {
          name: 'check_postbuild_cmds'
          type: 'dynamic'
        }
        {
          name: 'check_postrun_cmds'
          type: 'dynamic'
        }
        {
          name: 'check_prebuild_cmds'
          type: 'dynamic'
        }
        {
          name: 'check_prefix'
          type: 'string'
        }
        {
          name: 'check_prerun_cmds'
          type: 'dynamic'
        }
        {
          name: 'check_readonly_files'
          type: 'dynamic'
        }
        {
          name: 'check_short_name'
          type: 'string'
        }
        {
          name: 'check_sourcepath'
          type: 'string'
        }
        {
          name: 'check_sourcesdir'
          type: 'dynamic'
        }
        {
          name: 'check_stagedir'
          type: 'string'
        }
        {
          name: 'check_strict_check'
          type: 'boolean'
        }
        {
          name: 'check_tags'
          type: 'dynamic'
        }
        {
          name: 'check_time_limit'
          type: 'dynamic'
        }
        {
          name: 'check_unique_name'
          type: 'string'
        }
        {
          name: 'check_use_multithreading'
          type: 'dynamic'
        }
        {
          name: 'check_valid_prog_environs'
          type: 'dynamic'
        }
        {
          name: 'check_valid_systems'
          type: 'dynamic'
        }
        {
          name: 'check_variables'
          type: 'dynamic'
        }
        {
          name: 'facility'
          type: 'string'
        }
        {
          name: 'reframe_azure_data_version'
          type: 'string'
        }
      ]


var table_name = 'reframe'
resource table 'Microsoft.OperationalInsights/workspaces/tables@2025-07-01' = {
  name: '${table_name}_CL'
  parent: la

  properties: {
    plan: 'Analytics'

    retentionInDays: 30
    schema: {
      name: '${table_name}_CL'
        columns: concat(columns,[
            {
                name: 'check_job_completion_time'
                type: 'dateTime'
            }
            {
                name: 'TimeGenerated'
                type: 'dateTime'
            }
        ])
    }
  }
}

resource dcr 'Microsoft.Insights/dataCollectionRules@2024-03-11' = {
  name: 'reframe'
    dependsOn: [
      table
    ]
  location: location
  properties: {
    dataCollectionEndpointId: dce.id
    streamDeclarations: {
        'Custom-${table_name}_CL':{
            columns: concat(columns,[
            {
                name: 'check_job_completion_time'
                type: 'datetime'
            }
            {
                name: 'TimeGenerated'
                type: 'datetime'
            }
        ])
        }
    }
    destinations: {

      logAnalytics: [
        {
          name: 'la'
          workspaceResourceId: la.id

        }
      ]
    }
    dataFlows: [
      {

        captureOverflow: true
        streams: [
            'Custom-${table_name}_CL'
        ]
        destinations: [
          'la'
        ]

      }
    ]
  }
}

resource dce 'Microsoft.Insights/dataCollectionEndpoints@2024-03-11' = {
  name: 'reframe-dce'
  location: location
  properties: {

  }
}

// Monitoring Metrics Publisher Role Assignment
resource roleAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(dcr.id, '3913510d-42f4-4e42-8a64-420c390055eb')
  scope: dcr
  properties: {
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '3913510d-42f4-4e42-8a64-420c390055eb') // Monitoring Metrics Publisher
    principalId: publisher_principalId
    principalType: publisher_principalType
  }
}

output url string = '${dce.properties.logsIngestion.endpoint}/dataCollectionRules/${dcr.properties.immutableId}/streams/Custom-${table.name}?api-version=2023-01-01'
