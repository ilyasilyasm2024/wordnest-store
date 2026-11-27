CLOTHES=deck-row-a747aadc-926b-4b0e-81ec-d384242ddb26
TRAVEL=deck-row-e23bc3c0-6c66-4134-a88c-8c6115e1c295
HOME_=deck-row-e2dd4a96-aba8-4676-9c26-989e268cc23f
NATURE=deck-row-afa9c9d4-b510-4b9e-b7ec-b1dde88073de
FOOD=deck-row-20836e76-6d73-4ff8-b554-d266ae25cf69
GREET=deck-row-639011bd-ea12-4bb9-9181-d6a2528f1534
open_deck() { for i in 1 2 3 4; do $S/ui.sh tap $1 >/dev/null && return 0; $A shell input swipe 540 1500 540 700 250; sleep 0.8; done; return 1; }
