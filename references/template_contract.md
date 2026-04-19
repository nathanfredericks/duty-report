# `duty-report` template contract

The Typst function exported from `duty_report_template.typ` is:

```typst
#import "duty_report_template.typ": duty-report

#show: duty-report.with(
  year: <int>, month: <int>, day: <int>,
  residence: "<CODE>",
  staff: ( <staff-dict>, ... ),
  duty-question: [ ... ],              // content, optional ([] if skipped)
  incident-reports: ( "<digits>", ... ), // any count incl. 0
  rounds: ( <round-dict>, ... ),       // 1..3
)
```

## Building codes

| Code | Residence            |
|------|----------------------|
| CHA  | Chase Court          |
| CHI  | Chipman House        |
| CRF  | Christofor Hall      |
| CRO  | Crowell Tower        |
| CUT  | 55 University Ave    |
| DEN  | Dennis House         |
| EAT  | Eaton House          |
| RJH  | Roy Jodrey Hall      |
| SEM  | Seminary House       |
| WHI  | Whitman House        |
| WMH  | War Memorial House   |

Pass the **code**. The template resolves the full name for the `Residence:` line. Anything else fails with an explicit "not a valid building code" error listing the accepted codes.

## Staff

Each entry is a dictionary with exactly these three keys:

```typst
(firstName: "Nathan", lastName: "Fredericks", studentId: "400300722")
```

All three fields must be non-empty strings. `studentId` must match one of:

- 9 digits — `400300722`
- 7 digits — `1234567`
- 7 digits + lowercase letter — `1234567a`
- 6 digits + lowercase letter — `123456a`

The template sorts by `(lastName, firstName)` case-insensitively and joins with `", "` in the `RA Staff Member(s):` line. Callers do not pre-sort.

## Incident reports

Array of numeric strings (digits only, no `IR-` prefix). Any count, including zero:

```typst
incident-reports: (),                       // none
incident-reports: ("10000",),               // one
incident-reports: ("10000", "10042", ...),  // many
```

## Rounds

1 to 3 round dictionaries. Each has:

| Key        | Type    | Required | Notes                                                                 |
|------------|---------|----------|-----------------------------------------------------------------------|
| `start`    | `str`   | yes      | `HH:MM` 24-hour, or `""` for blank form                               |
| `end`      | `str`   | yes      | same as `start`                                                       |
| `sections` | `array` | yes      | may be empty — see below                                              |
| `comments` | content | optional | narrative paragraph that renders after the section list               |

Each section is `(label: <content|str>, comments: <content>)`. `label` is Typst content, so ordinals use superscript markup directly:

```typst
(label: [1#super[st] Floor], comments: [Clear and quiet.])
(label: [2#super[nd] Floor], comments: [Clear and quiet.])
(label: "2A",                comments: [All doors closed.])
(label: "3-Short",           comments: [Propped door on 302.])
```

If the round has no per-section breakdown, use `sections: ()` and put the whole write-up in `comments`:

```typst
(start: "22:00", end: "22:30", sections: (),
 comments: [All floors clear; building atmosphere calm.])
```

## Fully-populated example

```typst
#import "duty_report_template.typ": duty-report

#show: duty-report.with(
  year: 2026, month: 4, day: 19,
  residence: "DEN",
  staff: (
    (firstName: "Nathan",  lastName: "Fredericks", studentId: "400300722"),
    (firstName: "Charlie", lastName: "Hillier",    studentId: "400111222"),
  ),
  duty-question: [What is your favourite colour?],
  incident-reports: ("10042",),
  rounds: (
    (
      start: "20:00", end: "20:30",
      sections: (
        (label: [1#super[st] Floor], comments: [Clear and quiet.]),
        (label: [2#super[nd] Floor], comments: [Clear and quiet.]),
      ),
      comments: [Building atmosphere calm.],
    ),
    (
      start: "23:00", end: "23:30",
      sections: (),
      comments: [Quick walk-through; nothing to note.],
    ),
  ),
)
```

Filename produced by `scripts/build_report.py` for the above:
`2026-04-19-DEN-FredericksHillier.pdf`.
