from PIL import Image, ImageDraw

# Create a 1024x1024 image
size = 1024
img = Image.new('RGB', (size, size), color='#025043')
draw = ImageDraw.Draw(img)

# Draw white circle border
circle_size = int(size * 0.7)
circle_offset = (size - circle_size) // 2
circle_bbox = [circle_offset, circle_offset, circle_offset + circle_size, circle_offset + circle_size]
draw.ellipse(circle_bbox, outline='white', width=30)

# Draw diamond in center
diamond_size = int(size * 0.3)
center_x = size // 2
center_y = size // 2

diamond_points = [
    (center_x, center_y - diamond_size // 2),  # Top
    (center_x + diamond_size // 2, center_y),  # Right
    (center_x, center_y + diamond_size // 2),  # Bottom
    (center_x - diamond_size // 2, center_y)   # Left
]

draw.polygon(diamond_points, fill='white')

# Save the image
img.save('app_icon.png')
print("Icon created successfully!")
