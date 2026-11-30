#!/bin/bash
set -e

echo "== 1/7 Atualizando certificados CA (corrige erro de SSL ao baixar pacotes) =="
dnf update -y ca-certificates
update-ca-trust extract

echo "== 2/7 Instalando Java 21 (exigido pelo Jenkins) =="
dnf install -y java-21-openjdk git

echo "== 3/7 Instalando Node.js 20 (para builds/testes do app Node na pipeline) =="
dnf module enable -y nodejs:20 || true
dnf install -y nodejs

echo "== 4/7 Adicionando o repositorio oficial do Jenkins =="
curl --silent --location -o /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key

echo "== 5/7 Instalando o Jenkins =="
dnf install -y jenkins

echo "== 6/7 Habilitando e iniciando o servico =="
systemctl daemon-reload
systemctl enable --now jenkins

echo "== 7/7 Liberando a porta 8080 no firewall =="
firewall-cmd --permanent --add-port=8080/tcp
firewall-cmd --reload

echo ""
echo "== PRONTO =="
echo "node: $(node --version 2>/dev/null || echo 'erro')"
echo "npm: $(npm --version 2>/dev/null || echo 'erro')"
echo "Aguarde uns 20-30s e acesse http://localhost:8081 (porta redirecionada)"
echo "Senha inicial de administrador:"
sleep 15
cat /var/lib/jenkins/secrets/initialAdminPassword 2>/dev/null || echo "(ja configurado anteriormente)"
