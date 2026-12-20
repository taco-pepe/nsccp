import std/[asyncnet, asyncdispatch, strutils]
import main_server_settings

type
  ChatClient = ref object
    socket: AsyncSocket
    name: string

var clients: seq[ChatClient] = @[]

proc broadcast(message: string) {.async.} =
  # Copy the client list before broadcasting.
  var recipients: seq[ChatClient] = @[]

  for client in clients:
    recipients.add(client)

  for client in recipients:
    try:
      await client.socket.send(message & "\c\L")
    except CatchableError:
      discard

proc handleClient(socket: AsyncSocket) {.async.} =
  let name = (await socket.recvLine()).strip()

  if name.len == 0:
    socket.close()
    return

  let client = ChatClient(
    socket: socket,
    name: name
  )

  clients.add(client)

  echo name, " connected!"
  await broadcast("*** " & name & " joined the chat ***")

  try:
    while true:
      let message = await socket.recvLine()

      if message.len == 0:
        break

      echo name, ": ", message

      await broadcast(name & ": " & message)

  except CatchableError as e:
    echo "Client error: ", e.msg

  # Remove disconnected client.
  for i in countdown(clients.high, 0):
    if clients[i] == client:
      clients.delete(i)
      break

  socket.close()

  echo name, " disconnected."
  await broadcast("*** " & name & " left the chat ***")

proc serve() {.async.} =
  var server = newAsyncSocket()

  server.setSockOpt(OptReuseAddr, true)
  server.bindAddr(Port(SRV_PORT), SRV_ADDR)
  server.listen()

  echo "Server started on ", SRV_ADDR, ":", SRV_PORT

  while true:
    let socket = await server.accept()
    asyncCheck handleClient(socket)

asyncCheck serve()
runForever()
