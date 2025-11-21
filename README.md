# Chainguard-Based Ansible Execution Environment (EE)

This repository builds a working **Ansible Execution Environment (EE)** using a
**Chainguard private Python (dev) image** and a simple Dockerfile.

The resulting image is designed for **AWX / Ansible Automation Platform** and
includes:

- `ansible-core` (via apk)
- `ansible-runner` (via apk)
- Python dependencies (via `pip` + `_build/requirements.txt`)
- Ansible Galaxy collections (via `_build/requirements.yml`)
- System tools: `git`, `openssh-client`
- Non-root runtime user (`UID 65532`)
- Tested with `ansible-runner` in an AWX-style layout

**RECCOMMNED OPTION** – Simple Dockerfile EE based on CVE-free Chainguard minimal ee image

This is a plain OCI image with ansible-core, ansible-runner, Python deps, and collections, built from a Dockerfile. AWX doesn’t care how it’s built – as long as the container runs ansible-runner, it’s a valid EE. This path is simpler, more transparent, and works great with Chainguard images today.

* 	AWX doesn’t require ansible-builder at all.
*   Ship the Dockerfile-based EE as the primary path.
*   Document that it is AWX-compatible and validated with ansible-runner.

**NOT RECCOMENDED OPTION** (But works): Standard Ansible EE pattern (ansible-builder)

If you want to align with Red Hat docs and use execution-environment.yml as the source of truth, we can work toward that. There are some quirks with apk that we have to smooth out, but it works

## 1. Layout

```
.
├── Dockerfile
├── _build/
│   ├── requirements.txt
│   └── requirements.yml
└── README.md
```

## 2. Building the EE Image

```
docker build -t awx-ee-cg:latest .
```

Below is an example Grype scan of the built Execution Environment.  
This scan shows **0 vulnerabilities**, confirming the image is clean and secure.

![EE Security Scan](assets/grype-scan.png)

## 3. Local integration testing

### Run the test using the perpared runner directory

```
docker run --rm \
  -v /tmp/ee-test:/runner \
  awx-ee-cg:latest \
  run /runner -p test.yml -i inventory
```

### Expected Output

```
PLAY [localhost] ***************************************************************

TASK [debug] *******************************************************************
ok: [localhost] => {
    "msg": "Execution Environment is working"
}

PLAY RECAP *********************************************************************
localhost                  : ok=1    changed=0    unreachable=0    failed=0
```


### 4. Using in the AWX GUI

In the AWX UI, go to Execution Environments:

1. Click Add
2. Set: Name = Chainguard EE & Image = c<your-registry-path>:awx-ee-cg:latest
3. Save

### 5. Testing the EE

In Templates → Add → Job Template:

	•	Inventory: your test inventory
	•	Project: your project containing ee_test.yml
	•	Playbook: ee_test.yml
	•	Execution Environment: Chainguard EE

Save and launch the template.
