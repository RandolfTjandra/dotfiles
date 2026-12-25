import { createHash } from "node:crypto"
import { Plugin } from "@opencode/plugin"

const coordinatorAgent = "coordinator"
const threadMetadata = "dotfiles.project-coordinator.thread"
const threadKeyPattern = "^[a-z0-9]+(-[a-z0-9]+)*$"

export default Plugin.define({
  id: "dotfiles.project-coordinator",
  async setup(ctx) {
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "project_threads",
        description: "List this coordinator's named worker threads and their latest execution state.",
        input: { type: "object", properties: {}, additionalProperties: false },
        execute: async (_input, context) => {
          if (context.agent !== coordinatorAgent) {
            throw new Error("Open your pinned chat with the Coordinator agent to list project threads.")
          }

          const threads = []
          let cursor: string | undefined
          do {
            const page = await ctx.session.list(
              cursor ? { cursor } : { parentID: context.sessionID },
              { signal: context.signal },
            )
            for (const session of page.data) {
              if (session.parentID !== context.sessionID) continue
              const key = session.metadata?.[threadMetadata]
              if (typeof key !== "string") continue
              const running = (session.time.busy ?? 0) > (session.time.idle ?? 0)
              threads.push({
                key,
                sessionID: session.id,
                archived: session.time.archived !== undefined,
                running,
                lastOutcome: session.outcome,
              })
            }
            cursor = page.cursor.next ?? undefined
          } while (cursor)

          return { content: JSON.stringify(threads) }
        },
      })

      editor.add({
        name: "project_delegate",
        description: "Queue a user-requested assignment in an existing named project thread, or start that thread if it does not exist.",
        input: {
          type: "object",
          properties: {
            key: { type: "string", pattern: threadKeyPattern, maxLength: 64 },
            task: { type: "string", minLength: 1 },
          },
          required: ["key", "task"],
          additionalProperties: false,
        },
        execute: async (input, context) => {
          if (context.agent !== coordinatorAgent) {
            throw new Error("Open your pinned chat with the Coordinator agent to delegate project work.")
          }

          const { key, task } = input as { key: string; task: string }
          const text = task.trim()
          if (!text) throw new Error("Give the worker a non-empty assignment.")

          const options = { signal: context.signal }
          const parent = await ctx.session.get({ sessionID: context.sessionID }, options)
          if (parent.parentID) throw new Error("Delegate from a top-level coordinator chat.")

          // The server returns an existing session for the same ID, even on
          // concurrent requests, so a retry cannot create a duplicate thread.
          const threadID = createHash("sha256").update(`${parent.id}/${key}`).digest("hex")
          const worker = await ctx.session.create({
            id: `ses_${threadID}`,
            parentID: parent.id,
            title: `Work: ${key}`,
            agent: "build",
            model: parent.model,
            metadata: { [threadMetadata]: key },
          }, options)

          if (worker.parentID !== parent.id || worker.metadata?.[threadMetadata] !== key) {
            throw new Error(`Session ${worker.id} is not the expected worker for ${key}.`)
          }
          if (worker.time.archived !== undefined) {
            await ctx.session.update({ sessionID: worker.id, archived: false }, options)
          }

          const assignmentID = createHash("sha256")
            .update(JSON.stringify([worker.id, context.messageID, context.id, text]))
            .digest("hex")
          await ctx.session.prompt({
            id: `msg_${assignmentID}`,
            sessionID: worker.id,
            text,
            delivery: "queue",
          }, options)

          return { content: `Queued in ${key} (${worker.id}). OpenCode will report the worker's reply here.` }
        },
      })
    })
  },
})
