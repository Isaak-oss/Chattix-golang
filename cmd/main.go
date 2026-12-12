package main

import (
	"context"
	"time"

	core_logger "github.com/Isaak-oss/Chattix-golang.git/internal/core/logger"
	core_http_server "github.com/Isaak-oss/Chattix-golang.git/internal/core/transport/http/server"
)

func main() {
	ctx, _ := context.WithCancel(context.Background())

	// Logger
	loggerConfig := core_logger.NewConfigMust()
	logger, errLogger := core_logger.NewLogger(loggerConfig)
	if errLogger != nil {
		panic(errLogger)
	}

	// HTTP server
	config := core_http_server.NewConfigMust()
	server := core_http_server.NewServer(config)
	if err := server.Run(logger); err != nil {
		panic(err)
	}

	time.Sleep(2 * time.Second)

	if err := server.Shutdown(ctx, logger); err != nil {
		panic(err)
	}

}
