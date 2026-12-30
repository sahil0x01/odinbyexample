package main

import "core:container/pool"
import "core:container/priority_queue"
import "core:container/queue"
import "core:fmt"

// A pool holds reusable objects of one type. The type needs a link
// field (a pointer to itself) so the pool can chain its free list.
Node :: struct {
	link:  ^Node,
	value: int,
}

main :: proc() {
	// Queue: a growable ring buffer, FIFO.
	q: queue.Queue(int)
	assert(queue.init(&q, 4, context.allocator) == .None)
	defer queue.destroy(&q)
	queue.push_back(&q, 1)
	queue.push_back(&q, 2)
	queue.push_back(&q, 3)
	fmt.println("len:", queue.len(q), "front:", queue.front(&q), "back:", queue.back(&q))
	fmt.println("pop front:", queue.pop_front(&q), "| pop back:", queue.pop_back(&q), "| left:", queue.len(q))

	// Priority queue: a binary heap. The less procedure decides which
	// element comes out first; this one pops the smallest.
	pq: priority_queue.Priority_Queue(int)
	priority_queue.init(&pq, proc(a, b: int) -> bool { return a < b }, priority_queue.default_swap_proc(int))
	defer priority_queue.destroy(&pq)
	priority_queue.push(&pq, 30)
	priority_queue.push(&pq, 10)
	priority_queue.push(&pq, 20)
	fmt.println("pops in order:", priority_queue.pop(&pq), priority_queue.pop(&pq), priority_queue.pop(&pq))

	// Pool: get a pointer, put it back, reuse it. Objects are never
	// freed individually; destroy returns whole blocks.
	p: pool.Pool(Node)
	assert(pool.init(&p, "link") == .None)
	defer pool.destroy(&p)

	n := pool.get(&p)
	n.value = 7
	fmt.println("outstanding:", pool.num_outstanding(&p), "ready:", pool.num_ready(&p), "value:", n.value)
	pool.put(&p, n)
	fmt.println("after put: outstanding", pool.num_outstanding(&p), "ready", pool.num_ready(&p))

	again := pool.get(&p)
	fmt.println("same object reused:", again == n, "| value after put:", again.value)
	pool.put(&p, again)
}
