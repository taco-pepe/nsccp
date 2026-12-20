all:
	cd src/
	nim c main_server.nim
	cp main_server ../nsccp-server
	nim c main_client.nim
	cp main_client ../nsccp-client
clean:
	rm -f ./nsccp-server
	rm -f ./nsccp-client
run_server:
	./nsccp-server
run_client:
	./nsccp-client