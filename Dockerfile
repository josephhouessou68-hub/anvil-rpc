FROM ghcr.io/foundry-rs/foundry:latest

# Expose le port par défaut d'Anvil
EXPOSE 8545

# Lance Anvil en écoutant sur toutes les interfaces (0.0.0.0)
# --state permet de sauvegarder l'état sur un disque persistant (optionnel)
ENTRYPOINT ["anvil", "--host", "0.0.0.0", "--port", "8545", "--state", "/data/anvil-state.json", "--state-interval", "10"]

