## Orphan Process

### Definition
An **orphan process** is a process whose **parent process has terminated**, but the child process is still running.

### Key Points
- The parent process exits before the child finishes.
- The child process is **adopted by the `init` process (PID 1)** or system manager.
- The system ensures the orphan process continues running safely.

### Example
- Parent process creates a child.
- Parent process terminates.
- Child continues running and becomes an **orphan process**.


---

## Zombie Process

### Definition
A **zombie process** is a process that has **finished execution but still has an entry in the process table** because its parent has not yet read its exit status.

### Key Points
- The process is **already terminated**.
- It remains in the process table as **defunct**.
- Occurs when the parent does not call `wait()` to collect the child’s status.
- Seen in `ps` command as **Z** or **<defunct>**.

### Example
- Child process finishes execution.
- Parent process does not collect its exit status.
- The process becomes a **zombie process**.

## Gating

### Definition
**Gating** is a mechanism used to **control or restrict access to a resource, process, or operation** based on certain conditions or rules.

### Key Points
- It acts like a **checkpoint or control point**.
- Only allows an action to proceed if **specific conditions are satisfied**.
- Commonly used in **software development, CI/CD pipelines, and system processes**.
- Helps ensure **quality, security, or correctness** before proceeding.

### Example
- In a **CI/CD pipeline**, code must **pass tests before deployment**.  
- The tests act as a **gate** that controls whether deployment is allowed.


## Technical Debt

### Definition
**Technical debt** refers to the **extra work or problems created in the future when developers choose a quick or easy solution instead of a better long-term solution.**

### Key Points
- Happens when **speed is prioritized over good design or quality**.
- The system works now but may become **harder to maintain later**.
- Developers will eventually need to **fix, refactor, or improve the code**.

### Real-Life Scenario
A team needs to release a feature quickly before a deadline.  
Instead of writing clean and well-structured code, they write a **quick temporary solution**.

The feature works and gets released, but later:
- The code becomes **hard to modify**.
- Bugs start appearing.
- Developers must spend extra time **rewriting or fixing the code**.

That extra work required later is called **technical debt**.