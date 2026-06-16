Scheduling ETL with Windows Task Scheduler

Create a task that runs the ETL loader on a schedule (e.g., daily).

1. Open Task Scheduler → Create Task.
2. On the `General` tab set a name like `Insurance ETL` and choose `Run whether user is logged on or not`.
3. On the `Triggers` tab add a trigger (Daily, at 2:00 AM, for example).
4. On the `Actions` tab add a new action:
   - Action: `Start a program`
   - Program/script: `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe`
   - Add arguments:
     ```text
-NoProfile -WindowStyle Hidden -Command "Set-Location 'C:\Users\91808\Desktop\Projects\insurance-dashboard'; $env:DB_HOST='127.0.0.1'; $env:DB_PORT='5432'; $env:DB_NAME='insurance'; $env:DB_USER='postgres'; $env:DB_PASS='admin'; python .\scripts\load_etl.py"
     ```
5. Adjust `Start in` to the project folder.
6. Save the task; provide credentials when prompted.

Notes
- The task runs the Python loader which only processes files that changed (based on checksum), so it's safe to run frequently.
- To test the command locally, run the same PowerShell one-liner in a PowerShell prompt.
