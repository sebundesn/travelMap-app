# Terraform

| ディレクトリ | 内容 | state |
| --- | --- | --- |
| `bootstrap/` | state を置く S3 バケット（初回に1回だけ） | ローカル |
| `aws/` | 東京拠点：デュアルスタック VPC、EC2（Graviton）、SSM、EIP、Route 53 レコード、Budgets | S3 |

## 構成（aws/）

- VPC 10.0.0.0/16 と Amazon 提供の IPv6 /56。パブリックサブネット1つ、NAT ゲートウェイなし（固定費を避ける）
- セキュリティグループは 80/443 tcp のみ（IPv4・IPv6）。SSH は開けず、管理は SSM Session Manager
- EC2 は Amazon Linux 2023（arm64）、IMDSv2 必須、EBS 暗号化。初回起動で Docker、Compose、swap を入れる
- Route 53：`<domain>` と `tokyo.<domain>` に A／AAAA（TTL 60秒）
- Budgets：月 20 USD の 50・80・100％（実績）と 100％（予測）でメール通知

## 月額の目安（東京リージョン、2026年12月時点の概算）

| 項目 | 月額 |
| --- | --- |
| EC2 t4g.micro | 約 8 USD |
| パブリック IPv4（EIP） | 約 3.6 USD |
| EBS gp3 20GB | 約 2 USD |
| Route 53 ホストゾーン | 0.5 USD |
| 合計 | **約 14 USD（2,100円前後）** |

k3s を入れる段階で `instance_type = "t4g.small"`（約 +8 USD）に上げる。ドメイン代（.com で年 15 USD 前後）は登録した月の請求に乗るので、その月は Budgets の通知が来る。

## 手順

**0. ドメインを取得する**：AWS コンソールの Route 53 → ドメインの登録。ホストゾーンは自動で作られる。

**1. state 用バケット（初回のみ）**

```bash
cd infra/terraform/bootstrap
terraform init && terraform apply
```

**2. 東京拠点**

```bash
cd infra/terraform/aws
cp backend.hcl.example backend.hcl            # bucket に 1. の出力を入れる
cp terraform.tfvars.example terraform.tfvars  # domain と alert_email を入れる
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

Budgets の通知先メールに確認メールが届くので承認する。

**3. サーバに入る**（Session Manager プラグインが必要）

```bash
aws ssm start-session --target "$(terraform output -raw instance_id)"
docker compose version   # 初回起動の処理が終わっていれば表示される
```

## 削除

```bash
cd infra/terraform/aws && terraform destroy
```

state バケットは `prevent_destroy` で守っている。消すときは bootstrap の設定を外してから destroy する。
