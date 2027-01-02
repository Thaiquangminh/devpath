/* Lịch nhắc học: file .ics để thêm vào lịch của điện thoại hoặc máy tính (không cần server gửi thông báo). */

const pad = (n: number) => String(n).padStart(2, '0')
const stamp = (d: Date) => `${d.getFullYear()}${pad(d.getMonth() + 1)}${pad(d.getDate())}T${pad(d.getHours())}${pad(d.getMinutes())}00`
const text = (s: string) => s.replace(/[\\;,]/g, c => `\\${c}`).replace(/\r?\n/g, '\\n')

/** Sự kiện lặp mỗi ngày lúc `time` (HH:MM, giờ của máy). `until` (yyyy-mm-dd) là ngày cuối; bỏ trống thì lặp mãi. */
export function reminderIcs(title: string, time: string, minutes: number, until: string, now = new Date()): string {
  const [h, m] = time.split(':').map(Number)
  const start = new Date(now.getFullYear(), now.getMonth(), now.getDate(), h, m)
  if (start < now) start.setDate(start.getDate() + 1)
  const end = new Date(start.getTime() + minutes * 60000)
  const rule = /^\d{4}-\d{2}-\d{2}$/.test(until) ? `FREQ=DAILY;UNTIL=${until.replaceAll('-', '')}T235959` : 'FREQ=DAILY'
  return [
    'BEGIN:VCALENDAR', 'VERSION:2.0', 'PRODID:-//Miu//Study//VI', 'BEGIN:VEVENT',
    `UID:miu-study-${stamp(now)}@miu`, `DTSTAMP:${stamp(now)}`, `DTSTART:${stamp(start)}`, `DTEND:${stamp(end)}`, `RRULE:${rule}`,
    `SUMMARY:${text(title)}`,
    'BEGIN:VALARM', 'TRIGGER:PT0M', 'ACTION:DISPLAY', `DESCRIPTION:${text(title)}`, 'END:VALARM',
    'END:VEVENT', 'END:VCALENDAR', '',
  ].join('\r\n')
}
