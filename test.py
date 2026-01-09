import reframe as rfm
import reframe.utility.sanity as sn


@rfm.simple_test
class SimplePerfTest(rfm.RunOnlyRegressionTest):
    valid_systems = ["example"]
    valid_prog_environs = ["+ior"]

    executable = 'ior'
    executable_opts = [
        '-a POSIX -w -r -C -e -g -F -b 2M -t 2M -s 100 -o test.bin -D 60'
    ]

    reference = {
        'example:default': {
            'write_bandwidth_mib': (2_000, -0.05, 0.1, 'MiB/s'),
            'read_bandwidth_mib':  (3_000, -0.05, 0.5, 'MiB/s'),
        },
    }


    @sanity_function
    def validate_run(self):
        return sn.all([
            sn.assert_found(r'Summary of all tests:', self.stdout),
            sn.assert_found(r'^write\s+([0-9]+\.?[0-9]*)', self.stdout),
            sn.assert_found(r'^read\s+([0-9]+\.?[0-9]*)', self.stdout),
        ])


    @performance_function('MiB/s')
    def write_bandwidth_mib(self):
        return sn.extractsingle(r'^write\s+([0-9]+\.?[0-9]*)', self.stdout, 1, float)


    @performance_function('MiB/s')
    def read_bandwidth_mib(self):
        return sn.extractsingle(r'^read\s+([0-9]+\.?[0-9]*)', self.stdout, 1, float)