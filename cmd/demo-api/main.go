package main

import (
	"fmt"
	"net/http"
	"os"
)

func main() {

	mux := http.NewServeMux()
	mux.HandleFunc("/v1/healthcheck", healthcheckHandler)

	srv := &http.Server{
		Addr:    ":8080",
		Handler: mux,
	}

	err := srv.ListenAndServe()
	if err != nil {
		fmt.Println(err.Error())
	}
	os.Exit(1)
}

func healthcheckHandler(w http.ResponseWriter, r *http.Request) {
    fmt.Fprintln(w, "status: available")
    fmt.Fprintf(w, "environment: dev \n")
    fmt.Fprintf(w, "version: 1.0.0 \n")
}
