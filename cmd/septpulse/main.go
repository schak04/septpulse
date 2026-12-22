package main

import (
	"log"

	"github.com/joho/godotenv"
	"github.com/schak04/septpulse/internal/database"
)

func main() {
	if err := godotenv.Load(".env"); err != nil {
		log.Fatal("Error loading environment variables:", err)
	}

	db, err := database.Connect()
	if err != nil {
		log.Fatalf("Database connection failed: %v", err)
	}
	defer db.Close()

	log.Println("Successfully connected to the database! LessssGOOOOOOOOO!!")
}
