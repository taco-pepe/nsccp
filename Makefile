all:
	nim c src/main_server.nim
	cp src/main_server ./nsccp-server
	nim c --threads:on src/main_client.nim
	cp src/main_client ./nsccp-client
clean:
	rm -f ./nsccp-server
	rm -f ./nsccp-client
	rm -f src/main_server
	rm -f src/main_client
run_server:
	./nsccp-server
run_client:
	./nsccp-client