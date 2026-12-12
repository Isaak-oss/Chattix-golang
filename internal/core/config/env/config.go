package core_godotenv_config

import (
	"fmt"

	"github.com/joho/godotenv"
)

func LoadEnvs() error {
	if err := godotenv.Load(); err != nil {
		return fmt.Errorf("load .env: %w", err)
	}

	return nil
}
