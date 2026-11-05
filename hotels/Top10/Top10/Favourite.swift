//
//  Favourite.swift
//  Top10
//
//  Created by Нурали Муратов on 22.10.2026.
//

import Foundation

struct Favorite {
    let imageName: String
    let title: String
    let description: String

    static let all: [Favorite] = [
        Favorite(imageName: "pizza", title: "Pizza", description: "A crisp crust, melted mozzarella and tomato sauce. My favorite slice of comfort."),
        Favorite(imageName: "burger", title: "Burger", description: "A toasted bun, juicy patty and crunchy vegetables. A classic for a reason."),
        Favorite(imageName: "sushi", title: "Sushi", description: "Fresh flavors wrapped in rice and seaweed. Small bites with a beautiful balance."),
        Favorite(imageName: "ramen", title: "Ramen", description: "Springy noodles in a warm broth. The perfect bowl for a cozy evening."),
        Favorite(imageName: "tacos", title: "Tacos", description: "Soft tortillas packed with colorful toppings. Every bite brings something different."),
        Favorite(imageName: "pasta", title: "Pasta", description: "Twists of pasta coated in tomato sauce. Simple ingredients, big comfort."),
        Favorite(imageName: "pancakes", title: "Pancakes", description: "A fluffy stack with berries and maple syrup. A slow weekend morning on a plate."),
        Favorite(imageName: "donut", title: "Donut", description: "A soft ring with pink icing and sprinkles. A little treat that brightens the day."),
        Favorite(imageName: "icecream", title: "Ice Cream", description: "Scoops of creamy sweetness in a crunchy cone. My favorite sunny-day dessert."),
        Favorite(imageName: "croissant", title: "Croissant", description: "Golden, buttery layers with a delicate crunch. Best enjoyed fresh and warm.")
    ]
}
