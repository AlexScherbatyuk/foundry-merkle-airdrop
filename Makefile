include .env

.PHONY: all test clean deploy install snapshot format anvil 

install:; forge install foundry-rs/forge-std && forge install openzeppelin/openzeppelin-contracts@v5.4.0 && forge install dmfxyz/murky && forge install Cyfrin/foundry-devops

NETWORK_ARGS := --rpc-url http://localhost:8545 --account defaultKey --broadcast

ifeq ($(findstring --network sepolia,$(ARGS)),--network sepolia)
	NETWORK_ARGS := --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify --etherscan-api-key $(ETHERSCAN_API_KEY) -vvvv
endif

deploy:
	@forge script script/DeployMerkleAirdrop.s.sol:DeployMerkleAirdrop $(NETWORK_ARGS)

build:; foundryup && forge build
test:; forge test -vv
deploy-anvil: 
	@forge script script/DeployMerkleAirdrop.s.sol:DeployMerkleAirdrop --rpc-url 127.0.0.1:8545 --account defaultKey --broadcast -vvvv


build-zksync:; foundryup-zksync && forge build --zksync
test-zksync:; forge test --zksync -vv



#Interact
getSignature:; cast call 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512 "getMessageHash(address,uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 25000000000000000000 --rpc-url http://localhost:8545
sign:; cast wallet sign --no-hash $(shell cast call 0xe7f1725E7734CE288F8367e1Bb143E90bb3F0512 "getMessageHash(address,uint256)" 0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266 25000000000000000000 --rpc-url http://localhost:8545) --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 
claim:; forge script script/Interact.s.sol:ClaimAirdrop --rpc-url 127.0.0.1:8545 --private-key 0x59c6995e998f97a5a0044966f0945389dc9e86dae88c7a8412f4603b6b78690d --broadcast -vvvv


# foundry-merkle-airdrop % forge create src/BagelToken.sol:BagelToken --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL} --account devKey --legacy --zksync --broadcast -vvvv
# forge create src/MerkleAirdrop.sol:MerkleAirdrop --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL} --account devKey --legacy --zksync --broadcast --constructor-args 0x2a293f007d9171ff4f39a3ce0547971a13556c1ad1aeadb5d765bcdcbc61a4aa ${TOKEN_ADDRESS}
# cast call ${AIRDROP_ADDRESS} "getMessageHash(address,uint256)" 0x7e7cCf58d0670390B039d94cE2c3Cd54BeAE09Be 25000000000000000000 --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL}   
# cast wallet sign --no-hash 0x45e156fb39a07480225e908a43dbd8d70b17c2b36063bb4135a5fe7a9eb9f300 --account burn
# echo "signature" >> signature.txt
# forge script script/SplitSignature.s.sol:SplitSignature
# export V=28
# export R=0xc13fe5917cd843b5ce490a464c11c920a69afbaba8a603a380204b08a79fcd52
# export S=0x3a15c6769321b1c67f5b224f99885673dd34aa4d7aa880380d53b90d27d728df
# cast send ${TOKEN_ADDRESS} "mint(address,uint256)" "0x667c1aBD4E25BE048b8217F90Fc576780CCa8218" 100000000000000000000 --account devKey --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL}
# cast send ${TOKEN_ADDRESS} "transfer(address,uint256)" ${AIRDROP_ADDRESS} 100000000000000000000 --account devKey --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL}
# cast send ${AIRDROP_ADDRESS} "claim(address,uint256,bytes32[],uint8,bytes32,bytes32)" "0x7e7cCf58d0670390B039d94cE2c3Cd54BeAE09Be" 25000000000000000000 "[0x4fd31fee0e75780cd67704fbc43caee70fddcaa43631e2e1bc9fb233fada2394,0x81f0e530b56872b6fc3e10f8873804230663f8407e21cef901b8aeb06a25e5e2]" ${V} ${R} ${S} --account devKey --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL}
# cast call ${TOKEN_ADDRESS} "balanceOf(address)" "0x7e7cCf58d0670390B039d94cE2c3Cd54BeAE09Be" --rpc-url ${ZKSYNC_SEPOLIA_RPC_URL}
# cast --to-dec 0x0000000000000000000000000000000000000000000000015af1d78b58c40000