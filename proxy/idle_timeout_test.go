package proxy

import (
	"testing"
	"time"

	"go.chief.tools/flowguard-proxy/config"
)

// The fork closes idle TCP connections after 90 seconds. Upstream keeps them for
// 900, so this fails when a merge from upstream brings that back.
func TestServerClosesIdleTCPConnectionsAfter90Seconds(t *testing.T) {
	for _, scheme := range []string{"http", "https"} {
		t.Run(scheme, func(t *testing.T) {
			protocols := config.ProtocolSettings{HTTP1: true, HTTP2: true}
			tlsConfig := testServerTLSConfig(t)
			if scheme == "http" {
				tlsConfig = nil
			}
			server := startProtocolTestServer(t, protocols, tlsConfig, &protocolCaptureMiddleware{})
			if got := server.httpServer.IdleTimeout; got != 90*time.Second {
				t.Fatalf("idle timeout = %s, want 90s", got)
			}
		})
	}
}
