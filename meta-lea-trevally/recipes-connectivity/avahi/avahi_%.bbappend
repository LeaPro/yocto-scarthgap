# Apple Bonjour (DNS-SD) compatibility library (libdns_sd) on top of avahi-daemon: StreamSDK Lite publishes and browses its
# services through it, so the device runs a single mDNS responder.
PACKAGECONFIG:append:lea-trevally = " libdns_sd"
