Зашифровать переменную

```bash
echo -n "supersecretpassword" | ansible-vault encrypt_string
```

Запуск

```bash
ansible-playbook <playbook.yaml> --ask-vault-pass
```
