#!/bin/bash

AUTO_REBOOT=false
LOGFILE="/var/log/update-script.log"

# Verifica se foi passado o parâmetro --auto-reboot
for arg in "$@"; do
  if [ "$arg" == "--auto-reboot" ]; then
    AUTO_REBOOT=true
  fi
done

# Redireciona toda a saída para o log e também mostra na tela
exec > >(tee -a "$LOGFILE") 2>&1

echo
echo "📝 Iniciando atualização em $(date)"

echo
echo '🔍 Testando conexão com a internet...'
echo

if command -v speedtest-cli &> /dev/null; then
  speedtest-cli
else
  echo "⚠️ speedtest-cli não está instalado."
fi

echo
echo '📦 Atualizando pacotes APT...'
echo

sudo apt update && sudo apt full-upgrade -y

echo
echo '📦 Atualizando Flatpaks...'
echo

if command -v flatpak &> /dev/null; then
  flatpak update -y
else
  echo "⚠️ flatpak não está instalado."
fi

echo
echo '📦 Atualizando pacotes Snap...'
echo

if command -v snap &> /dev/null; then
  sudo snap refresh
else
  echo "⚠️ snap não está instalado."
fi

echo
echo '🛡️ Atualizando AdGuard...'
echo

if command -v adguard-cli &> /dev/null; then
  adguard-cli update
else
  echo "⚠️ adguard-cli não está instalado."
fi

echo
echo '🧹 Removendo pacotes obsoletos...'
echo

sudo apt autoremove -y

echo
echo '📊 Informações do sistema...'
echo

if command -v fastfetch &> /dev/null; then
  fastfetch
else
  echo "⚠️ fastfetch não está instalado."
fi

# Verifica se é necessário reiniciar
if [ -f /var/run/reboot-required ]; then
  echo
  echo '⚠️ É necessário reiniciar o sistema!'
  
  if [ "$AUTO_REBOOT" = true ]; then
    echo '🔁 Reiniciando automaticamente...'
    sudo reboot
  else
    while true; do
      read -p "🔁 Pronto para reiniciar? [S/N]: " sn
      case $sn in
        [Ss]* ) echo 'Reiniciando...'; sudo reboot; break;;
        [Nn]* ) echo 'Saindo...'; exit;;
        * ) echo "Por favor, digite [S] ou [N]";;
      esac
    done
  fi
fi

echo
echo "✅ Atualização concluída em $(date)"

