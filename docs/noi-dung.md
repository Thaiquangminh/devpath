# Content format

The lessons themselves are written in Vietnamese. The headings `## Bài:`, `### Bài tập`, `### Đáp án`, `### Trắc nghiệm` and `## Test` are read by the parser: keep them exactly as written.

## Quick way: one .md file is one topic

The **Bài học** (Lessons) page has a **Tải file mẫu** (download template) button and a text box.

    # Topic name
    A one-line description

    ## Bài: Lesson name
    Theory
    ### Bài tập
    Exercise
    ### Đáp án
    Answer
    ### Trắc nghiệm
    #### Question?
    - [x] Right
    - [ ] Wrong
    > Explanation

    ## Test
    ### Question?
    - [x] Right
    - [ ] Wrong
    > Explanation

Exercise, answer, quiz and test are all optional. Each Test section ends a week; without one, every 7 lessons form a week. Uploading a file with the same topic name replaces all old content and keeps progress by lesson number.

Only administrators add, edit, delete and download lesson files.

## Full way: many files

Lessons live in the database. Add or edit them on the Lessons page; changes apply immediately without a restart. Editing files in `content/` on your machine does **not** change loaded lessons: upload again.

You can upload:
- a `.zip` containing the topic folder (the folder name is the topic id: lowercase unaccented letters, digits, hyphens);
- or individual `.md`, `.sql` files into a chosen topic. Files that share names across weeks (`week.md`, `quiz.md`) need a zip.

Upload only adds and overwrites files, never deletes. To remove one, download the topic, delete the topic, and upload the version without it. The whole topic is validated before saving; if anything is wrong, nothing is saved. Limits: 20 MB per request, 30 MB unzipped.

    content/<topic>/topic.md
    content/<topic>/week-01/week.md
    content/<topic>/week-01/day-001.md
    content/<topic>/week-01/quiz.md
    content/<topic>/week-04/big-exam.md      (every 4 weeks)
    content/<topic>/week-26/final-exam.md    (last week)

## topic.md

    ---
    title: AWS chuyên sâu
    description: Short description
    order: 2
    status: ready        (soon = shown as "Sắp mở", coming soon)
    ---

## week.md
The front matter has `week`, `title`, `focus`.

## day-NNN.md

    ---
    day: 1
    title: Lesson name
    goal: Goal
    output: What to hand in
    ---

    <!-- theory -->
    Theory (Markdown)

    <!-- exercise -->
    Exercise

    <!-- answer -->
    Answer

    <!-- quiz -->
    ## Question?
    - [x] Right
    - [ ] Wrong
    > Explanation

The `quiz` section is optional and written like `quiz.md` below. Learners take it under the lesson and are graded. These questions also join the week's pool, so they appear in weekly tests, big tests, mock exams and review; do not copy questions already in `quiz.md`.

SQL labs sit next to the day file and need both the task and answer:
`day-001.notebook.task.sql` / `.answer.sql`, `day-001.big.task.sql` / `.answer.sql`.

## quiz.md

    ---
    title: Test tuần 1
    ---

    ## Question?
    - [x] Correct answer (exactly one line is marked)
    - [ ] Wrong
    - [ ] Wrong
    - [ ] Wrong
    > Explanation

Any Markdown may go between the question and the answers: code, data tables, a scenario. Text between `` ` `` in questions, answers and explanations shows as code, between `**` as bold. Answers are shuffled, so do not write "the first answer" or "the last two" in explanations.

    ## What does this code print?

    ```csharp
    Console.WriteLine(1 + 1);
    ```

    - [x] `2`
    - [ ] `11`
    > Adding two integers.

A weekly test takes 40 questions, a big test 100, the final 120 (fewer if the pool is smaller).

Answer positions are shuffled when the paper is built. Do not leave an answer empty. Test history and review schedules are tied to a question's **content**, so adding, removing or reordering questions is safe; editing the text (including extra material) makes it a new question and the old results no longer count.

## Adding a topic
Create a folder with the structure above, zip it and upload; number weeks consecutively from 1 and keep day numbers unique.
