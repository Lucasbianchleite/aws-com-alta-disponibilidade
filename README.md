# WordPress com alta disponibilidade na AWS

Laboratório de arquitetura com **Application Load Balancer**, **Auto Scaling**, **RDS** e **EFS**. O objetivo é estudar como separar aplicação, banco de dados e armazenamento compartilhado e como recuperar instâncias automaticamente.

## Arquitetura

```text
Internet → ALB → Auto Scaling Group → EC2 (WordPress)
                                   ↘ RDS (banco)
                                   ↘ EFS (arquivos)
```

| Componente | Papel |
| --- | --- |
| VPC, subnets e grupos de segurança | Isolamento e controle de tráfego |
| ALB | Distribuição de requisições e verificação de saúde |
| Auto Scaling Group | Reposição e escala das instâncias |
| RDS | Banco de dados gerenciado |
| EFS | Arquivos compartilhados entre instâncias |
| Docker Compose | Execução do WordPress em cada EC2 |

## Guia de implementação

1. [Rede e subnets](docs/configurações-de-rede.md)
2. [Grupos de segurança](docs/grupos-de-segurança.md)
3. [RDS](docs/rds.md) e [EFS](docs/efs.md)
4. [EC2](docs/ec2.md) e [bootstrap do WordPress](BOOTSTRAP.md)
5. [Load Balancer](docs/load-balancer.md) e [Auto Scaling](docs/ASG.md)

O script [userdata.sh](userdata.sh) demonstra o bootstrap em Amazon Linux 2. Ele exige configuração externa e não contém credenciais. Revise [BOOTSTRAP.md](BOOTSTRAP.md) antes de executá-lo.

## Validação

Após provisionar o laboratório, confirme que o ALB mostra alvos saudáveis, que a aplicação continua acessível após a substituição de uma instância e que os arquivos compartilhados permanecem disponíveis. Verifique os logs de bootstrap em `/var/log/user-data.log`.

Este repositório documenta um laboratório. Ajuste rede, segredos, backups e custos antes de usar a arquitetura em outro ambiente.
