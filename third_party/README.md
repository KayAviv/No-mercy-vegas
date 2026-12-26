# Optional game development repositories

These are pinned source checkouts outside the native Godot project. They do not ship in the app or execute during the mobile build. Fetch only the component you intend to evaluate, for example:

```sh
git submodule update --init --depth 1 -- third_party/Effekseer
git submodule status
```

| Source | License reported upstream | Evaluation for Vegas |
|---|---|---|
| [jrouwe/JoltPhysics](https://github.com/jrouwe/JoltPhysics/tree/cdd8a157201ff4268b6d7158fcc42004a1b81b3b) | MIT | Compare with the Godot physics backend before adding any native code. The current driving simulation uses custom movement. |
| [TokisanGames/Terrain3D](https://github.com/TokisanGames/Terrain3D/tree/ea9067bfcecf8f91d2db0cf96697b4ff7010f5a7) | MIT | Consider for the desert outskirts. Geographic accuracy requires separate elevation and street data. |
| [effekseer/Effekseer](https://github.com/effekseer/Effekseer/tree/b5700082b49bc5f919610880dafddc90211a9a4e) | MIT | Prototype impact particles and tire spray with a matching Godot integration. The authoring project alone does not supply the runtime plugin. |
| [Zylann/godot_voxel](https://github.com/Zylann/godot_voxel/tree/5c13111d4589f0a2b0ea7fb07837776ab714230b) | MIT | Only for editable terrain. Evaluate as an alternative to Terrain3D. |
| [recastnavigation/recastnavigation](https://github.com/recastnavigation/recastnavigation/tree/9f4ce64458dfae86e1239c525ddc219c4e9e06f1) | Zlib | Evaluate navigation meshes for pedestrians and fighters against built-in Godot navigation before compiling a separate library. |

Before shipping any component, check its pinned license and notices, bundled dependencies and asset rights, test the relevant mobile architectures and profile on devices. Do not use a recursive submodule checkout in production builds without reviewing the dependency tree.
