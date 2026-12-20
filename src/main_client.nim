import std/[asyncnet, asyncdispatch, threadpool, strutils]
import main_client_settings

var disconnected = false
var client: AsyncSocket

proc receiveMessages(socket: AsyncSocket) {.async.} =
  try:
    while true:
      let message = await socket.recvLine()

      if message.len == 0:
        break

      echo "\n", message

  except CatchableError as e:
    echo "\nConnection error: ", e.msg

  disconnected = true

proc connectClient(name: string) {.async.} =
  client = newAsyncSocket()

  await client.connect(SRV_ADDR, Port(SRV_PORT))
  await client.send(name & "\n")

  echo "Connected to ", SRV_ADDR, ":", SRV_PORT
  echo "Type /quit to disconnect."

  asyncCheck receiveMessages(client)

echo "Welcome to TacoChat!"
stdout.write("Username: ")
stdout.flushFile()

let username = stdin.readLine().strip()

if username.len == 0:
  quit("Username cannot be empty.")

waitFor connectClient(username)

var input = spawn stdin.readLine()

while not disconnected:
  if input.isReady():
    let message = ^input

    if message == "/quit" or message.len == 0:
      break

    asyncCheck client.send(message & "\n")
    input = spawn stdin.readLine()

  poll()

client.close()
echo "Disconnected."
