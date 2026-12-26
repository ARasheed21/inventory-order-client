# Feature 008: Product images

The app part of
[Product images: design for backend and app](https://github.com/ARasheed21/Inventory-Management-System/blob/main/docs/superpowers/specs/2026-12-26-product-images-design.md),
approved on 26 December 2026. That document is binding; this one lists what it means for the customer.

## What the customer can do

- See products as a grid with photos: two columns on a phone, more on a wide screen. With text above 1.5 times the
  normal size it is a list with a small photo on the left.
- Swipe between the photos of a product, and tap one to see it full screen and zoom in.
- Recognise each line of the cart by its photo.
- See the photos this phone has already loaded without a connection.

## Rules

- A product without a photo, or whose photo does not load, shows a neutral picture in the same space. The page does
  not move and shows no error for a photo.
- The grid and the cart load the small file. The product page loads the large one and shows the small one until it
  arrives. Every photo is decoded at the size it is drawn, except full screen, where it can be zoomed.
- The phone keeps up to 500 files for 30 days. They stay after signing out, because they are public.
- Photos come through the same certificate pins as the API.
- Saved products from before the update stay, and get their photos with the next answer of the server.
- The photo grows from the grid into the product page, unless the phone asks for reduced motion.
- A screen reader hears "Photo 2 of 4 of Desk Lamp" on the product page, and nothing about photos in the grid and cart.

## Not included

Adding photos in the app, photos on orders, and the web app.
