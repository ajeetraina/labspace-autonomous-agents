# Lab 3 · Autonomous Build & Test

> ⏱️ ~15 minutes · *Goal: let the agent build and test inside the sandbox's own
> Docker daemon — never touching your host.*
>
> 🖥️ `sbx`/agent prompts run **on your laptop**. Use the IDE on the right to read
> the same code and verify the diff.

The Product Catalog has a known bug to fix (a Kafka message drops the `upc` field),
plus a full **Testcontainers** integration suite. This is the perfect autonomous
task: a clear goal, real tests to prove success, and container builds — all of
which the sandbox handles in its **own Docker daemon**.

## Step 1 · Hand the agent a real task

In your sandbox session (the `sbx run claude` from Lab 2), give it the goal —
not the steps:

```text no-run-button
There's a bug where the Kafka "product_created" message is missing the product's
UPC. Find it, fix it in src/services/ProductService.js, then add or update an
integration test that asserts the UPC is present in the published message. Run the
unit and integration tests until they pass.
```

Let it run **without approving each command.** It will edit source, run
`npm run unit-test`, and spin up real PostgreSQL / Kafka / LocalStack containers
via Testcontainers to run `npm run integration-test`.

## Step 2 · Notice where the containers run

This is the key moment. Run this **on your laptop** while the agent is testing:

```bash no-run-button
docker ps
```

You'll see **nothing from the agent** — no Postgres, no Kafka, no LocalStack. Those
containers are running inside the **sandbox's own Docker daemon**, not your host's.
The agent built and ran a full integration environment and your host Docker is
pristine.

> [!IMPORTANT]
> This is the supply-chain and blast-radius win in one: the agent pulled images,
> built layers, and ran services entirely inside the microVM. If any of those
> images were malicious, they ran in a disposable VM behind a network proxy — not
> on your machine with your daemon and your socket.

## Step 3 · Review the outcome, not the commands

When the agent reports success, **review the diff** — that's your new approval
surface. Open the file it changed on the right to compare against what you expected:

- :fileLink[ProductService.js]{path="catalog-service-node/src/services/ProductService.js"}

The integration test it should land on looks like this — note the `upc` assertion
that guards the bug from ever returning:

```javascript no-run-button
it("should publish a Kafka message when creating a product", async () => {
  const product = { name: "Kafka Test Product", upc: "123456789013", price: 19.99 };
  await productService.createProduct(product);

  const message = await kafkaConsumer.waitForMessage("products", 5000);
  expect(message.action).toBe("product_created");
  expect(message.upc).toBe(product.upc);   // 👈 the regression guard
});
```

## Step 4 · From inner loop to a clean handoff

Ask the agent to package its own work:

```text no-run-button
Now build the application image inside this sandbox and tag it catalog-service:agent.
Show me the build output and confirm layer caching was used.
```

The `docker build` runs in the sandbox daemon. When you're happy with the result,
*you* — not the agent — decide to bring it to the host or push it. The agent
proposes; the human (or your CI policy) disposes.

> [!TIP]
> This is the inner-loop → outer-loop boundary done right. The agent owns the fast,
> messy iteration inside the sandbox. The artifact crosses into your trusted
> environment only after review.

## ✅ Recap

You gave an autonomous agent a real bug-fix-and-test task and let it run without
approval loops — safely, because its builds and Testcontainers ran in the
sandbox's own Docker daemon, invisible to your host. You reviewed the **outcome**
(the diff and the passing tests), not every command. Next, you'll push autonomy
into security: hardening the supply chain.
