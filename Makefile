include .env

.PHONY: all test clean deploy install snapshot format anvil 

install:; forge install foundry-rs/forge-std && forge install openzeppelin/openzeppelin-contracts@v5.4.0 && forge install dmfxyz/murky