# Bootstrap do WordPress

`userdata.sh` é um exemplo para **Amazon Linux 2**. Ele instala Docker, monta EFS com TLS e inicia WordPress apontando para RDS. A configuração de rede, grupos de segurança, RDS, EFS e ALB está descrita nos demais documentos deste repositório.

## Configuração exigida

Antes de executar o script, forneça `RDS_ENDPOINT`, `DB_NAME`, `DB_USER`, `DB_PASS` e `EFS_FS_ID` ao processo. `RDS_PORT` é opcional (padrão: 3306). A senha não deve ser commitada nem colocada literalmente no user data, que pode ser lido por quem tem acesso à instância ou ao template. Use um serviço de segredos e um perfil IAM com acesso mínimo para obter a senha durante o bootstrap.

O script falha imediatamente quando falta uma variável obrigatória. Ele salva a senha em `/opt/wordpress/db_password` com permissão 600 e a entrega ao contêiner como segredo do Docker Compose. Revise a forma de provisionar e renovar esse arquivo para seu ambiente.

## Verificação

```bash
sudo bash -n userdata.sh
sudo docker compose -f /opt/wordpress/compose.yaml ps
sudo tail -n 50 /var/log/user-data.log
mountpoint /mnt/efs
```

A imagem do WordPress está fixada para evitar atualizações inesperadas. Planeje atualizações de segurança e backups de RDS e EFS antes de usar este exemplo além de um laboratório.
