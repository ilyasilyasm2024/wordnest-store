CLOTHES=deck-row-17a43e4d-ad21-4329-ba2a-50044b0d385f
TRAVEL=deck-row-40803b1b-a1c4-441e-9946-b656dc7c7f29
HOME_=deck-row-134e86c9-4917-4ea2-a266-531c26cabe9d
NATURE=deck-row-7cf5f8eb-d8df-4749-be34-b9a44f74bc31
FOOD=deck-row-dc4b82c2-312b-40f7-b9e9-23ed87e3daf4
GREET=deck-row-2921a42b-2b99-44d4-a3d2-e1704a9265dc
open_deck() { for i in 1 2 3 4; do $S/ui.sh tap $1 >/dev/null && return 0; $A shell input swipe 540 1500 540 700 250; sleep 0.8; done; return 1; }
