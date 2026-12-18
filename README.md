# Deep Space Communication Relay (DSRC)

DSRC is a chat client and server for communication through signals 
as defined in the game Message From Deep Space.

A public version is online at 
https://dscr.dixonary.co.uk/
and you are very welcome to join!

To take part you will need your dictionary. On Windows 10, this can be 
found at

`C:\Users\[Your account name]\AppData\LocalLow\Applesinmypants\The Message From Deep Space\DICTIONARY-1.save`

Locate this file with the file picker or drag it on to the website and 
it will load your dictionary.

## Architecture

The server is split into two parts: a file server and a websocket server. 
Both are written in Haskell. Internally on my machine they run on ports 
3100 and 3101, as defined in the .env file (and are reverse-proxied).

The client is raw HTML/CSS/JS and all found in the public/ folder.

## Word of caution

A number of URLs are hardcoded in mfds.js to point at my own server; 
you should change those before deploying or before running locally for testing 
purposes, otherwise you'll be testing against the live server :)

## Message Specification

The DSCR supports a message corresponding to broadcast text, plus a number of auxiliary messages that can be sent. All messages are of this exact format:

```hs
/[A-Z](,-?[0-9]+)+/
```

That is, an uppercase latin letter (the SIGNIFIER) followed by a comma, then one or more comma-separated integers, which can be positive, negative or 0.

All of the comma-separated values after the signifier correspond to integer SIGNALS like those sent by our friends in MFDS.

### Communication Flow

To connect to the server for the first time, open a websocket connection to the server. It will then be waiting for your first message.

Your first message to the server should be a `S` message specifying the call sign you want to use. You will then receive a `K` indicating that you can use it, or a `U` meaning it's in use and asking you to choose another (with another `S` messages). Once you have a `K`, you can send messages with `M`, and will receive them with `R`. The server will start by sending the recent history of the server, with a series of `R` messages.

### Client -> Server Messages

Signifier | Meaning       | Followed by
----------|---------------|------------
S         | Set Call Sign | ONE integer in the range [0,4095], corresponding to a four-digit OCTAL number (the user's call sign). <br><br>If a 0 is given as a second integer (say `S,1024,0`), the message is interpreted as a reconnection attempt - this MUST only be used if the client used the specified call sign within the last 30 seconds.
M         | Broadcast Message | One or more integers. These are interpreted as literal signals in the same way that MFDS interprets them, so a positive integer `12345` corresponds to the integer `12345` (in decimal) and the negative integer `-123` corresponds to the dictionary word specified as `-123`. The server does not have an upper bound on the length of these integers, but it is recommended not to use integers outside the range [-2^32,2^32-1] for general compatibility with clients.

### Server -> Client Messages

SIGNIFIER | Meaning | Followed by
----------|---------|-------------
R         | Received Message | Three or more integers.<br><br>The first is the call sign of the author (in decimal as specified in the `S` command) which should be converted to octal before display.<br><br>The second is the *message sequence number*, a rolling identifier which increments by 1 for every message received, and SHOULD be displayed near the message.<br><br>The third singal onwards are the signals sent by the given user, to be interpreted as described above.
K         | Call sign OK | The call sign that the user has been assigned. In the current MFDS implementation this will only ever be the one specified by an `S` command.
E         | Reconnect OK | Nothing - this indicates a reconnection attempt was successful and no other information is conveyed. The client can continue to use the call sign they sent in their reconnect message.
U         | Call sign in use | The call sign that was requested. The client will not be permitted to send messages until they have set a different call sign and sent it to the server with a `S` message.
C         | Call signs update | A comma-separated list of call signs that the server recognises as currently being in use. You can use this list to pre-forbid people from requesting a call sign and/or display it as a list of active users. (the DSCR main client only shows the total count)

### "Encrypted" messages

In general, clients can interpret signals however they like. (For example, feel free to add confetti!) DSCR reserves a very small number of message signals for special behaviour across clients.

Messages whose first signal is in the range [-65535,-65533] are related to so-called encrypted messages. These messages are not actually encrypted, but clients are encouraged to render them differently to normal messages. For example, some use them as "channels" which get put into different tabbed views. The DSCR main client will hide any messages for which the user has not added the given key. 

First Signal | Meaning | Followed by
-------------|---------|-------------
`-65534` | ADD KEY | One signal (the ENCRYPTION KEY), which should be added to the list of client keys.
`-65533` | REMOVE KEY | One signal (the ENCRYPTION KEY), which should be removed from the list of client keys.
`-65535` | ENCRYPTED MESSAGE | One signal (the ENCRYPTION KEY) which can be any integer; then any message (sequence of signals).

Clients SHOULD NOT send messages to the server if the first signal is `-65534` or `-65533`. They will be broadcast like standard messages, which is likely to cause confusion.

Messages that start with `-65535` SHOULD be sent to the server as normal, and interpretation of received encrypted messages is up to the client. Your client CAN offer alternative ways to build encrypted messages rather than having the user manually specify the signal `-65535` at the start of such messages.

Since the encryption key is also one signal, it can be interpreted in the same way as other signals - it might correspond to a dictionary word for example.
