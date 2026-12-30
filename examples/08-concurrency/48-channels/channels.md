---
title: Channels
slug: channels
chapter: concurrency
order: 4
run: odin run channels.odin -file
gotcha: "`chan.create_buffered(chan.Chan(int), 4, context.allocator)` has no default allocator, so leaving the third argument out fails with `Parameter 'allocator' of type 'Allocator' is missing`; receive from a closed channel first drains what is buffered and only then returns `ok = false`."
glossary: [channel, producer-consumer]
related: [threads, wait-groups]
odin: dev-2026-12
---

A channel is a typed queue between threads: one sends, another receives, and the channel handles the waiting and the synchronisation. `core:sync/chan` provides buffered channels (a fixed-capacity buffer, sends wait only when full) and unbuffered ones (sender and receiver meet). This program runs a producer and a consumer over a buffered channel and uses a second channel to return the total.

<!-- code: channels.odin -->
<!-- output: output.txt -->

`chan.create_buffered(chan.Chan(int), 4, context.allocator)` creates a channel of `int` with room for four values; the type is spelled `chan.Chan(int)` because it is a generic instantiation. `chan.send(ch, value)` returns a `bool` (false once the channel is closed), and `chan.recv(ch)` returns `(value, ok)`. The producer sends 1 through 5 and then calls `chan.close`, which is how a receiver learns there is no more data. `chan.destroy` frees the channel; with an explicit allocator argument it is the allocator you passed.

The consumer loops `recv` until `ok` is false: the closed channel drains its buffer first, so all five values are summed (15) before the loop ends. It sends the total back on a second, one-slot channel that `main` receives from. Because sends and receives on a channel are synchronisation points, the consumer's writes are visible to the thread that receives its result without any extra memory barrier.

`chan.try_send` and `chan.try_recv` are the non-blocking versions, and `chan.send_with_timeout` / `chan.recv_with_timeout` take a `time.Duration`. For many producers the pattern does not change: share the send end, have each producer close nothing, and let the single owner of the channel close it after a wait group says all producers are done.
