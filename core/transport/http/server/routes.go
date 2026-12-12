package core_http_server

import "net/http"

type Routes struct {
	mux *http.ServeMux
}
