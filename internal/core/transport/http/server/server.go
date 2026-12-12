package core_http_server

import (
	"context"
	"errors"
	"fmt"
	"net/http"
	"time"

	core_logger "github.com/Isaak-oss/Chattix-golang.git/internal/core/logger"
	"go.uber.org/zap"
)

type HTTPServer struct {
	httpServer *http.Server
	mux        *http.ServeMux
	config     Config
}

func NewServer(config Config) *HTTPServer {
	mux := http.NewServeMux()

	return &HTTPServer{
		mux:    mux,
		config: config,
		httpServer: &http.Server{
			Addr:              config.Addr,
			Handler:           mux,
			ReadHeaderTimeout: 5 * time.Second,
		},
	}
}

// Run starts the HTTP server.
func (h *HTTPServer) Run(l *core_logger.Logger) error {
	l.Info("Starting HTTP Server...")
	if err := h.httpServer.ListenAndServe(); err != nil {
		if errors.Is(err, http.ErrServerClosed) {
			l.Warn("HTTP server stopped")
			return nil
		}
		l.Warn("HTTP server error", zap.Error(err))
		return fmt.Errorf("failed to start HTTP server: %w", err)
	}
	l.Info("Http Server Listening on ")

	return nil
}

// Shutdown gracefully shuts down the server.
func (h *HTTPServer) Shutdown(ctx context.Context, l *core_logger.Logger) error {
	l.Info("Shutting down HTTP server...")

	if err := h.httpServer.Shutdown(ctx); err != nil {
		l.Info("failed to shutdown HTTP server")
		return fmt.Errorf("failed to shutdown HTTP server: %w", err)
	}

	return nil
}
