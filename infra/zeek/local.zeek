##! BankSOC Lab — Zeek Local Site Policy
##! Enables JSON logging for conn, dns, http, ssh, and notice logs.

@load base/frameworks/logging
@load base/protocols/conn
@load base/protocols/dns
@load base/protocols/http
@load base/protocols/ssh
@load base/frameworks/notice
@load policy/tuning/json-logs.zeek

# Force JSON output for all Zeek logs
redef LogAscii::use_json = T;
redef LogAscii::json_timestamps = JSON::TS_ISO8601;

# Define BankSOC internal zones
redef Site::local_nets += {
    10.10.10.0/24,
    10.20.10.0/24,
    10.30.10.0/24,
};

# Notice policy: log unexpected Corp -> DMZ or WAN -> Corp connections
hook Notice::policy(n: Notice::Info)
{
    add n$actions[Notice::ACTION_LOG];
}
