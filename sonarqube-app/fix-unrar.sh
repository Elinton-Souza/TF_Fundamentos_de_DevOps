#!/bin/bash
set -e

echo "== Baixando o unrar oficial (RarLab), que suporta RAR5 =="
cd /tmp
curl -fsSL -o rar.tar.gz https://www.rarlab.com/rar/rarlinux-x64-723.tar.gz
tar -xzf rar.tar.gz

echo "== Limpando extracao parcial anterior =="
rm -rf /sonarqube-app/app
mkdir -p /sonarqube-app/app

echo "== Extraindo a aplicacao =="
/tmp/rar/unrar x -y /sonarqube-app/sonarqube-node-crud.rar /sonarqube-app/app/

echo "== Extracao concluida. Conteudo: =="
ls -la /sonarqube-app/app/
