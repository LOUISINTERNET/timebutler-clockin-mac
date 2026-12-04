import Foundation
import Testing

struct StatusBarPresentationTests {
    private let fetchedAt = Date(timeIntervalSince1970: 1_000_000)
    private let summary = WorkSummary(commitmentMinutes: 480, workedMinutes: 192, remainingMinutes: 288, percentDone: 40, breakMinutes: 30)

    @Test func signedOutStatesShowTheWarningSymbolWithoutTitle() {
        let expected = StatusBarPresentation(symbolName: "clock.badge.exclamationmark", title: "")
        #expect(StatusBarPresentation.make(session: .notConfigured, status: nil, summary: nil, fetchedAt: nil, now: fetchedAt) == expected)
        #expect(StatusBarPresentation.make(session: .expired, status: nil, summary: nil, fetchedAt: nil, now: fetchedAt) == expected)
    }

    @Test func activeSessionWithoutStatusShowsThePlainClock() {
        let presentation = StatusBarPresentation.make(session: .active(.apiToken), status: nil, summary: nil, fetchedAt: nil, now: fetchedAt)
        #expect(presentation == StatusBarPresentation(symbolName: "clock", title: ""))
    }

    @Test func idleShowsNoTitle() throws {
        let idle = try Fixture.decode(TimeClockStatus.self, from: "status-idle")
        let presentation = StatusBarPresentation.make(session: .active(.apiToken), status: idle, summary: summary, fetchedAt: fetchedAt, now: fetchedAt)
        #expect(presentation == StatusBarPresentation(symbolName: "clock", title: ""))
    }

    @Test func runningShowsTodaysWorkTimeAndFlipsAtTheFullMinute() throws {
        let running = try Fixture.decode(TimeClockStatus.self, from: "status-running")
        let session = SessionState.active(.oauth(email: "user@example.com"))
        // 192 saved minutes plus 14400 s on the server; 59 s later it is still 7:12, 60 s later 7:13.
        #expect(StatusBarPresentation.make(session: session, status: running, summary: summary, fetchedAt: fetchedAt, now: fetchedAt.addingTimeInterval(59)) == StatusBarPresentation(symbolName: "play.circle.fill", title: "7:12"))
        #expect(StatusBarPresentation.make(session: session, status: running, summary: summary, fetchedAt: fetchedAt, now: fetchedAt.addingTimeInterval(60)) == StatusBarPresentation(symbolName: "play.circle.fill", title: "7:13"))
    }

    @Test func runningWithoutSummaryShowsTheSymbolWithoutTitle() throws {
        let running = try Fixture.decode(TimeClockStatus.self, from: "status-running")
        let presentation = StatusBarPresentation.make(session: .active(.apiToken), status: running, summary: nil, fetchedAt: fetchedAt, now: fetchedAt.addingTimeInterval(60))
        #expect(presentation == StatusBarPresentation(symbolName: "play.circle.fill", title: ""))
    }

    @Test func pausedKeepsTodaysWorkTimeFrozen() throws {
        let paused = try Fixture.decode(TimeClockStatus.self, from: "status-paused")
        let presentation = StatusBarPresentation.make(session: .active(.apiToken), status: paused, summary: summary, fetchedAt: fetchedAt, now: fetchedAt.addingTimeInterval(3600))
        #expect(presentation == StatusBarPresentation(symbolName: "pause.circle.fill", title: "7:12"))
    }

    @Test func waitingShowsTheBadgeAndTheSavedTime() throws {
        let waiting = try Fixture.decode(TimeClockStatus.self, from: "status-waiting")
        let presentation = StatusBarPresentation.make(session: .active(.apiToken), status: waiting, summary: summary, fetchedAt: fetchedAt, now: fetchedAt.addingTimeInterval(500))
        #expect(presentation == StatusBarPresentation(symbolName: "clock.badge", title: "3:12"))
    }
}
