#!/bin/bash
set -e

SONAR_VERSION="25.12.0.117093"

echo "== 1/8 Criando area de swap (2GB) para evitar falta de memoria =="
if [ ! -f /swapfile ]; then
  fallocate -l 2G /swapfile
  chmod 600 /swapfile
  mkswap /swapfile
  swapon /swapfile
  grep -q '/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >> /etc/fstab
fi
free -h

echo "== 2/8 Instalando Java 21 e utilitarios =="
dnf install -y java-21-openjdk unzip curl

echo "== 3/8 Ajustando parametros de kernel exigidos pelo Elasticsearch interno do SonarQube =="
cat > /etc/sysctl.d/99-sonarqube.conf << 'EOF'
vm.max_map_count=524288
fs.file-max=131072
EOF
sysctl --system

echo "== 4/8 Ajustando limites de arquivos/processos para o usuario sonarqube =="
cat > /etc/security/limits.d/99-sonarqube.conf << 'EOF'
sonarqube   -   nofile   131072
sonarqube   -   nproc    8192
EOF

echo "== 5/8 Criando usuario dedicado sonarqube (sem login, nao-root) =="
getent group sonarqube >/dev/null || groupadd --system sonarqube
getent passwd sonarqube >/dev/null || useradd --system -g sonarqube -d /opt/sonarqube -s /sbin/nologin sonarqube

echo "== 6/8 Baixando e instalando o SonarQube Community Build ${SONAR_VERSION} =="
if [ ! -d /opt/sonarqube ]; then
  cd /opt
  curl -fsSL -o sonarqube.zip "https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-${SONAR_VERSION}.zip"
  unzip -q sonarqube.zip
  mv "sonarqube-${SONAR_VERSION}" sonarqube
  rm -f sonarqube.zip
fi
chown -R sonarqube:sonarqube /opt/sonarqube

echo "== 7/8 Limitando a memoria que o SonarQube tenta usar (host com pouca RAM) =="
if ! grep -q "^sonar.search.javaOpts" /opt/sonarqube/conf/sonar.properties 2>/dev/null; then
  cat >> /opt/sonarqube/conf/sonar.properties << 'EOF'

sonar.search.javaOpts=-Xmx512m -Xms512m
sonar.web.javaOpts=-Xmx512m -Xms256m
sonar.ce.javaOpts=-Xmx512m -Xms256m
EOF
fi
chown sonarqube:sonarqube /opt/sonarqube/conf/sonar.properties

echo "== 8/8 Criando o servico systemd (sem iniciar automaticamente no boot) =="
cat > /etc/systemd/system/sonarqube.service << 'EOF'
[Unit]
Description=SonarQube Community Build
After=network.target

[Service]
Type=forking
User=sonarqube
Group=sonarqube
ExecStart=/opt/sonarqube/bin/linux-x86-64/sonar.sh start
ExecStop=/opt/sonarqube/bin/linux-x86-64/sonar.sh stop
LimitNOFILE=131072
LimitNPROC=8192
Restart=on-failure
StartLimitIntervalSec=120
StartLimitBurst=3

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable sonarqube

echo "== Liberando a porta 9000 no firewall =="
firewall-cmd --permanent --add-port=9000/tcp
firewall-cmd --reload

echo "== Extraindo a aplicacao Node CRUD (alvo da analise) =="
dnf install -y epel-release 2>/dev/null || true
dnf install -y unrar-free 2>/dev/null || true
mkdir -p /sonarqube-app/app
cd /sonarqube-app
if [ -f sonarqube-node-crud.rar ]; then
  (unrar-free x -y sonarqube-node-crud.rar app/ 2>/dev/null) || echo "AVISO: unrar-free nao deu conta (RAR5) - vamos usar o unrar oficial depois."
fi

echo ""
echo "== PRONTO (instalacao) =="
echo "O servico NAO foi iniciado ainda de proposito. Para iniciar, de forma controlada, rode:"
echo "  sudo systemctl start sonarqube"
echo "Acompanhe com: systemctl status sonarqube"
