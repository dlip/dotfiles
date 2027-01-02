{ pkgs, monitoring }:
pkgs.testers.runNixOSTest {
  name = "monitoring-loopback";
  nodes = {
    server = { lib, ... }: {
      imports = [ monitoring ];
      # Exercise the real exporter without starting the dashboards or collector.
      services.grafana.enable = lib.mkForce false;
      services.prometheus.enable = lib.mkForce false;
      # Don't let the firewall mask a regression in the bind address.
      networking.firewall.allowedTCPPorts = [ 9100 ];
    };
    client = { };
  };
  testScript = ''
    start_all()
    server.wait_for_unit("prometheus-node-exporter.service")
    server.wait_until_succeeds("curl -fsS http://127.0.0.1:9100/metrics -o /dev/null")
    client.wait_until_succeeds("ping -c 1 server")
    client.fail("curl -4 --connect-timeout 3 http://server:9100/metrics")
  '';
}
