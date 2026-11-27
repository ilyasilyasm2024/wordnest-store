CLOTHES=deck-row-1e7591cf-ebe6-4856-8e3a-5f4832cda31f
TRAVEL=deck-row-a39b2acd-e222-408c-a236-9552d23cddf9
HOME_=deck-row-2caf3c53-ca0e-4348-a0f9-a96587de7d0f
NATURE=deck-row-2c294307-39e5-4b5b-850d-d45894c61eb7
FOOD=deck-row-ef2b8919-0f7a-485b-a1b7-f7f34d23eab2
GREET=deck-row-ac93d9b0-9989-4224-a281-86985b8a05f2
open_deck() { for i in 1 2 3 4; do $S/ui.sh tap $1 >/dev/null && return 0; $A shell input swipe 540 1500 540 700 250; sleep 0.8; done; return 1; }
