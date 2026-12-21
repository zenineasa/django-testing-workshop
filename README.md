# Django Testing Workshop: TaskFlow

A small, server-rendered task manager used to learn how to introduce automated testing into an existing application. The application uses **Python, Django, SQLite, HTML, CSS and vanilla JavaScript**.

The repository deliberately starts with a working application but without an automated test suite or CI pipeline. The exercises guide you through understanding the code, adding tests at multiple levels, and making those tests run automatically on GitHub Actions.

## Learning outcomes

By the end, you should be able to:

- Read an unfamiliar Django application and identify its important behaviours.
- Add focused Python unit and Django integration tests.
- Test browser-side JavaScript without opening a browser.
- Write browser-level interaction tests with Playwright.
- Run checks consistently through a Makefile and npm scripts.
- Configure GitHub Actions so pull requests are tested automatically.
- Review failures, diagnose regressions, and explain what each test protects.

## Application features

TaskFlow currently supports:

- Creating tasks with a title and optional description.
- Listing tasks, newest first.
- Editing and deleting tasks.
- Marking tasks complete or pending.
- Filtering by status and searching by title or description.
- Basic server-side validation.

There is no authentication or user separation. This is intentional: keep the application small enough that the workshop can focus on testing.

## Prerequisites

Install:

- Python 3.11 or newer
- Node.js 20 or newer and npm
- Git
- `make` (optional, but used by the recommended workflow)
- A GitHub account for the CI exercise

Playwright will install its own browser during setup.

## Run the application

From the repository root:

```bash
make setup
make migrate
make run
```

Open <http://127.0.0.1:8000/tasks/>.

If you do not have `make`, run the equivalent commands manually:

```bash
python3 -m venv .venv
source .venv/bin/activate                 # Windows: .venv\Scripts\activate
pip install -r backend/requirements.txt
cd backend
python manage.py migrate
python manage.py runserver
```

In a second terminal, install the JavaScript development dependencies:

```bash
npm install
```

## The recommended path through the workshop

Do the work in order. Commit each milestone separately and open a pull request for it. Do not start by writing dozens of tests: first understand the application and agree what behaviour it is supposed to have.

### Milestone 0 — Get oriented

1. Create your own GitHub repository from this project (or push this ZIP's contents to a new repository).
2. Read this README completely.
3. Run the app and manually try every feature.
4. Inspect `backend/tasks/`, especially `models.py`, `forms.py`, `views.py` and `urls.py`.
5. Inspect `frontend/static/js/task-list.js`.
6. Draw a small request-flow diagram: browser → URL route → view → model/database → template → browser.
7. Record at least five behaviours that could break without being obvious.

**Deliverable:** a short `docs/codebase-notes.md` explaining the architecture, how to run the app, and the behaviours you intend to protect.

### Milestone 1 — Define expected behaviour

Before testing, write down the expected behaviour for the main features. Include normal cases and edge cases.

Suggested cases:

- A task with a valid title is created.
- A title containing only whitespace is rejected.
- A title longer than 200 characters is rejected.
- A task can be edited.
- A task can be marked complete and pending.
- A task can be deleted.
- Searching is case-insensitive and checks both title and description.
- Status filters do not accidentally include tasks from another status.
- A missing task returns a 404 response.

**Deliverable:** `docs/behaviour-specification.md`. Be precise: describe observable outcomes, not implementation details.

### Milestone 2 — Python unit tests

Use `pytest`, `pytest-django` and `pytest-cov`.

1. Add the development dependencies to `backend/requirements-dev.txt`.
2. Configure pytest in `backend/pytest.ini`.
3. Create `backend/tasks/tests/`.
4. Add model tests for defaults, string representation and timestamps.
5. Add form tests for valid and invalid input.
6. Add tests for any business logic you extract from views.
7. Use fixtures or factories to avoid repeating setup code.

Run:

```bash
make test-python
make coverage-python
```

Aim for meaningful coverage, not a high percentage achieved by testing implementation details. Test the important branches and failure cases.

**Deliverable:** Python tests pass locally and a short note explaining what is a unit test in this codebase.

### Milestone 3 — Django integration tests

Add tests for the HTTP interface using Django's test client or pytest-django.

Cover:

- List page returns successfully.
- Create form is displayed on GET.
- Valid POST creates a database record and redirects.
- Invalid POST does not create a record and shows validation errors.
- Edit, complete, pending and delete actions persist correctly.
- Search and status filters return the expected tasks.
- Unknown task IDs return 404.
- Unsafe state-changing requests use POST, not GET.

Do not mock the database in these tests. The purpose is to verify that routing, views, forms and persistence work together.

**Deliverable:** integration tests with clear names and assertions about both HTTP responses and database state.

### Milestone 4 — JavaScript unit tests

Use Vitest and jsdom.

1. Read `frontend/static/js/task-list.js`.
2. Separate pure filtering logic from DOM manipulation if that makes it easier to test.
3. Add tests for empty search, case-insensitive search, matching descriptions, and status filtering.
4. Add tests for important DOM behaviour such as showing the empty state.
5. Test edge cases rather than simply asserting that a function returns something.

Run:

```bash
npm test
```

**Deliverable:** JavaScript tests run without starting Django or opening a real browser.

### Milestone 5 — Browser interaction tests

Use Playwright to test the application as a user would.

At minimum, automate this workflow:

1. Open the task list.
2. Create a task.
3. Confirm it appears.
4. Edit its title.
5. Mark it complete.
6. Filter to completed tasks.
7. Search for it.
8. Delete it.
9. Confirm it is no longer displayed.

Also test invalid form submission and at least one empty-state scenario.

Keep browser tests independent: each test should create the data it needs and should not rely on the order in which tests run. Use a dedicated test database, never your normal development database.

Run:

```bash
make test-e2e
```

**Deliverable:** Playwright tests that can run repeatedly from a clean checkout.

### Milestone 6 — One-command developer workflow

Complete the Makefile and npm scripts so a developer can use a small, documented set of commands.

Required commands:

- `make setup`
- `make run`
- `make migrate`
- `make test-python`
- `make test-js`
- `make test-e2e`
- `make test`
- `make lint`
- `make clean`

The `make test` command should run all automated test layers. Ensure the README accurately documents prerequisites and commands.

**Deliverable:** a new contributor can clone the repository, follow the README, and run the full test suite.

### Milestone 7 — GitHub Actions and pull-request protection

Create a workflow under `.github/workflows/` that runs on pull requests and pushes to the main branch.

Prefer separate jobs for:

- Python checks and tests.
- JavaScript checks and tests.
- Playwright browser tests.

The workflow should install dependencies from committed dependency files, run migrations against an isolated test database where needed, and fail the pull request if a check fails. Upload Playwright reports or traces when browser tests fail.

After the workflow is green, configure the repository's branch protection / ruleset so the required CI checks must pass before merging.

**Deliverable:** a pull request showing all checks passing, plus a short explanation of what happens when a test fails.

### Milestone 8 — Prove the tests catch regressions

A test suite that is always green may not be protecting much. Deliberately introduce one regression at a time, such as:

- Change title validation so whitespace-only titles are accepted.
- Break the status filter.
- Make the edit view ignore the submitted title.
- Change the JavaScript search to be case-sensitive.

For each mutation:

1. Run the relevant test locally.
2. Confirm that at least one test fails for the right reason.
3. Revert the mutation.
4. Run the full suite again.

**Deliverable:** `docs/regression-examples.md` with the mutation, the test that caught it, and the failure's meaning.

## Suggested Git workflow

Use small, reviewable pull requests. For example:

```text
main
 ├── docs/codebase-notes
 ├── docs/behaviour-specification
 ├── test/python-unit-tests
 ├── test/django-integration-tests
 ├── test/javascript-unit-tests
 ├── test/playwright-e2e
 ├── build/test-commands
 └── ci/github-actions
```

Each PR should include:

- What changed and why.
- How you tested it.
- Any known gaps or trade-offs.
- A screenshot or short recording for visible UI changes, where useful.

Do not commit `.venv/`, `node_modules/`, local SQLite databases, secrets, or Playwright output directories.

## Ground rules

- Understand code before changing it.
- Tests should describe externally meaningful behaviour.
- Avoid testing Django internals or private implementation details.
- Do not mock something merely because mocking is possible. Use real database integration tests where appropriate.
- Keep unit tests fast and focused; reserve browser tests for critical user journeys.
- Never make tests depend on execution order or pre-existing local data.
- Do not weaken or delete a test simply to make CI green. Investigate the failure.
- AI tools may help explain code or errors, but you must be able to explain every test and every assertion you submit.

## Repository map

```text
django-testing-workshop/
├── backend/
│   ├── config/                 # Django project settings and root URLs
│   ├── tasks/                  # TaskFlow application
│   │   ├── migrations/
│   │   ├── templates/tasks/
│   │   ├── models.py
│   │   ├── forms.py
│   │   ├── views.py
│   │   └── urls.py
│   ├── manage.py
│   └── requirements.txt
├── frontend/
│   └── static/
│       ├── css/
│       └── js/
├── .github/workflows/          # To be completed during the CI milestone
├── docs/                       # Your workshop deliverables
├── Makefile
├── package.json
└── README.md
```

## Completion checklist

- [ ] I can explain the request flow through this application.
- [ ] I documented expected behaviour before writing tests.
- [ ] Python unit tests cover important model/form/business rules.
- [ ] Django integration tests cover HTTP behaviour and persistence.
- [ ] JavaScript unit tests run without a browser.
- [ ] Playwright tests cover critical user journeys.
- [ ] Tests run through documented commands from a clean checkout.
- [ ] GitHub Actions runs the checks on pull requests.
- [ ] Branch protection requires CI checks to pass.
- [ ] I demonstrated that deliberate regressions are caught.
