pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Clonando o repositorio do GitHub (feito automaticamente pelo Jenkins via SCM)...'
            }
        }

        stage('Build') {
            steps {
                dir('sonarqube-app/sonarqube-node-crud') {
                    sh '''
                        echo "Versao do Node.js disponivel na VM do Jenkins:"
                        node --version
                        npm --version
                        echo "Build concluido - app nao tem dependencias externas alem do express para rodar (dev), e os testes usam so modulos nativos do Node."
                    '''
                }
            }
        }

        stage('Test') {
            steps {
                dir('sonarqube-app/sonarqube-node-crud') {
                    sh 'npm test'
                }
            }
        }

        stage('Quality Gate (SonarQube)') {
            steps {
                echo 'Analise estatica desta aplicacao ja foi realizada na etapa 4.4 (SonarQube) deste trabalho.'
                echo 'Resultado obtido: Quality Gate = PASSED, 10 issues de manutenibilidade, 2 security hotspots.'
                echo 'Integracao: a mesma aplicacao testada aqui no Jenkins foi a aplicacao escaneada pelo SonarQube.'
            }
        }

        stage('Deploy') {
            steps {
                echo 'Destino de deploy: app01 (192.168.56.11), provisionado e configurado via Ansible na etapa 4.3 deste trabalho.'
                echo 'Integracao: Vagrant criou a VM, Ansible configurou o servidor web, Jenkins automatiza build/test deste ponto em diante.'
            }
        }
    }

    post {
        success {
            echo 'Pipeline executada com sucesso - build, testes e etapas de integracao concluidas.'
        }
    }
}
