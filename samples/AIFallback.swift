// Excerpt: retry with backoff, then fall back to a lighter model.
/// The answer streams in: `onPartial` receives the whole text so far each time
/// more arrives.
///
/// Model choice, per request:
/// - The main model runs until Google says its daily quota is spent. That is
///   remembered until Google's next reset (midnight Pacific), and every request
///   in between goes straight to the lighter model without a wasted call.
/// - After the reset the main model is tried again by itself.
/// - Short-lived trouble (503, "high demand", a per-minute 429) is retried on the
///   main model with backoff, which is only possible before the first text arrives.
///   If that fails, this one request uses the lighter model.

    // MARK: - Public entry point

    static func send(
        system: String,
        turns: [Turn],
        schema: [String: Any]? = nil,
        onPartial: @escaping @MainActor (String) -> Void = { _ in }
    ) async throws -> String {
        guard let key = KeychainStore.read(keyAccount), !key.isEmpty else { throw Failure.noKey }

        if mainModelAvailable {
            var lastFailure: Failure = .busy
            for attempt in 0...retryDelays.count {
                do {
                    let reply = try await request(model: model, key: key, system: system, turns: turns, useSearch: schema == nil, schema: schema, onPartial: onPartial)
                    if attempt > 0 { log.info("\(model, privacy: .public) succeeded on retry \(attempt)") }
                    return reply
                } catch let failure as Failure where failure.canFallBack {
                    lastFailure = failure
                    guard failure.isTransient, attempt < retryDelays.count else { break }
                    let wait = retryDelays[attempt] + Double.random(in: 0...maxJitter)
                    log.warning("\(model, privacy: .public) busy. Retry \(attempt + 1) of \(retryDelays.count) in \(wait, format: .fixed(precision: 1))s")
                    try await Task.sleep(for: .seconds(wait))
                }
            }

            if schema == nil, case .quota(let detail) = lastFailure, Failure.isDailyQuota(detail) {
                // Search has a quota of its own. Same model, no search, before giving the model up for the day.
                do {
                    let reply = try await request(model: model, key: key, system: system, turns: turns, useSearch: false, schema: nil, onPartial: onPartial)
                    log.info("\(model, privacy: .public) answered without search. Search quota is spent, the model's is not")
                    return reply
                } catch let failure as Failure where failure.canFallBack {
                    if case .quota(let d) = failure, Failure.isDailyQuota(d) { markMainExhausted() }
                }
            } else if case .quota(let detail) = lastFailure, Failure.isDailyQuota(detail) {
                // Structured requests (food lookup) skip the no-search retry, but the daily limit is the same.
                markMainExhausted()
            } else {
                log.warning("\(model, privacy: .public) still busy after \(retryDelays.count) retries. Using \(fallbackModel, privacy: .public) for this request only")
            }
        }

        let reply = try await request(model: fallbackModel, key: key, system: system, turns: turns, useSearch: false, schema: schema, onPartial: onPartial)
        log.info("\(fallbackModel, privacy: .public) answered")
        return reply
    }

