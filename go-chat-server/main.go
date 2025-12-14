package main

import (
	"log"
	"net/http"

	"github.com/gorilla/websocket"
)

// upgrader HTTP → WebSocket
var upgrader = websocket.Upgrader{
	CheckOrigin: func(r *http.Request) bool {
		return true // allow all origin (UNTUK BELAJAR)
	},
}

// simpan semua client yang connect
var clients = make(map[*websocket.Conn]bool)

func handleWebSocket(w http.ResponseWriter, r *http.Request) {
	// upgrade ke websocket
	ws, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		log.Println("Upgrade error:", err)
		return
	}
	defer ws.Close()

	clients[ws] = true
	log.Println("Client connected")

	for {
		// baca pesan (STRING / JSON – bebas)
		messageType, msg, err := ws.ReadMessage()
		if err != nil {
			log.Println("Read error:", err)
			delete(clients, ws)
			break
		}

		log.Println("Message:", string(msg))

		// broadcast ke semua client
		for client := range clients {
			err := client.WriteMessage(messageType, msg)
			if err != nil {
				log.Println("Write error:", err)
				client.Close()
				delete(clients, client)
			}
		}
	}
}

func main() {
	http.HandleFunc("/ws", handleWebSocket)

	log.Println("WebSocket server running on :8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
