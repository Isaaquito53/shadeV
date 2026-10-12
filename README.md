# shadeV
Cook your own shaders and update values and changes in real time.

---

## What is shadeV?
**shadeV** is a Windows application (.exe) made using godot. As a shader enthusiast and a ShaderToy enjoyer, one day I had the idea to make a local application dedicated on the load, save and update of fragment shaders. 
This first prototype was made using C++ and the Vulkan API. Then, I decided to migrate this project to godot and I started liking it. As a result, I have created the application with the following features:

- **File:**
  - *Load* any *.gdshader file*. You will see its code on the left side of the screen and the result on the canvas of the right side.
  - *Save* the current *.gdshader file*. This option is used to *Save File As...*, so you will save the .gdshader (the code), not the result. (You can use the *ctrl+S* shortcut)
  - You can *Create a new empty shader*, wiping everything on the left side.
  - You can also use *Load shader template*. This option not only will wipe the code, but you will have the default .gdshader code to start cooking your own.
- **Shader:**
  - Take a *Screenshot* of the current result of your shader (the right side) and choose where to save it.
  - *Reset transformations* made in the canvas. These transformations are explained in the **Canvas Transformations** section.
  - You can define *Uniforms* in your shader and change its value from the *Unifroms*. The result in the Canvas will be automatically updated when you change any uniform.
- **Canvas Transformations:**
  - Use *ctrl+left click* to move the canvas. The code section is transparent, so you will be able to see your result at any time.
  - Use *ctrl+mouse wheel* to zoom-in/scale-up or zoom-out/scale-down the canvas.
- **About the .gdshader code:**
  - The code that you edit is .gdshader code, so you can do the same things that you would do in the shader editor section of godot. This application uses a custom syntax highlight to color the code.
If you have any suggestion about this do not hesitate to acknowledge me about it.
  - Use the *+* and *-* options (bottom right corner in the code section) to change the font_size.
- **Errors:** whenever your .gdshader code has an error it will be displayed on top of the canvas and the canvas will show the default result (blank). Sometimes the line that has the error can be wrong.

## Acknowledgements
I would like to thank Iñigo Quilez (co-creator of ShaderToy and a huge inspiration of mine). Without his porject and articles I would never have fallen in love with shader and its power.
I also want to thank kenney.nl for the free KenneyFonts (the font used in this project is Kenney Pixel).
Last but not least, I want to thank godot and the godot community. 

## How do you pronounce **shadeV**?
You can pronounce **shadeV** like *"sha"+"dev"* or like *"shade"+"leter V"*. If you don't like this pronunciation, don't worry call it what you want.

---

Made by Isaaquito53 aka izzqy
