# Test cases for rules.yaml. This file is never run.


def randomness():
    # ruleid: insecure-randomness-py
    bad = random.randint(0, 9)
    # ok: insecure-randomness-py
    good = secrets.randbelow(10)


def logging_secrets(master_password, name):
    # ruleid: secret-in-log-py
    print(master_password)
    # ruleid: secret-in-log-py
    print(f"value: {master_password}")
    # ruleid: secret-in-log-py
    logger.info(master_password)
    # ok: secret-in-log-py
    print("Enter your password")
    # ok: secret-in-log-py
    print(name)


def ciphers(key, iv):
    # ruleid: weak-cipher-py
    DES.new(key, DES.MODE_ECB)
    # ruleid: weak-cipher-py
    AES.new(key, AES.MODE_CBC, iv)
    # ok: weak-cipher-py
    AES.new(key, AES.MODE_GCM)


def handler():
    # ruleid: input-to-shell-py
    os.system("ls " + request.args.get("dir"))
    # ruleid: input-to-shell-py
    subprocess.run(input("cmd: "), shell=True)
    # ok: input-to-shell-py
    os.system("ls /tmp")
    # ruleid: input-to-file-path-py
    open(request.args.get("name"))
    # ok: input-to-file-path-py
    open(os.path.basename(request.args.get("name")))
