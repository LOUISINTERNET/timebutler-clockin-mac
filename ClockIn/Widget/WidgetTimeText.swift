import Foundation

/// The one number the widget is about (FR-C3): today's net work time including the running
/// session while running or waiting, the running break while paused, today's saved time while
/// idle. Without a work summary today's time is unknown, so the widget shows a dash.
enum WidgetTimeText {
    static func main(status: TimeClockStatus, summary: WorkSummary?, fetchedAt: Date, now: Date) -> String {
        switch status.status {
        case .running, .waiting:
            summary.map { DurationFormatting.hoursMinutesSeconds(seconds: $0.workedSeconds(including: status, fetchedAt: fetchedAt, now: now)) } ?? "–"
        case .paused:
            DurationFormatting.hoursMinutesSeconds(seconds: LiveClock.breakSeconds(status: status, fetchedAt: fetchedAt, now: now))
        case .idle:
            summary.map { DurationFormatting.signedHoursMinutes(minutes: $0.workedMinutes) } ?? "–"
        }
    }
}
