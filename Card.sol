// SPDX-License-Identifier: GPL-3.0
pragma solidity ^0.7.4;

enum suits {Spades, Hearts, Diamonds, Clubs}
enum ranks {Two, Three, Four, Five, Six, Seven, Eight, Nine, Ten, Jack, Queen, King, Ace}

contract Hand {
    struct Card {
        suits suit;
        ranks rank;
    }
    Card[] private deck;

    function createDeck() public {
        for (uint i = 0; i < 4; i++) {
            for (uint j = 0; j < 13; j++) {
                deck.push(Card(suits(i), ranks(j)));
            }
        }
    }

    function getCard(uint index) public view returns (bytes32, bytes32) {
        Card memory card = deck[index];
        return (card.suit, card.rank);
    }
}