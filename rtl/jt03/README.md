# JT03 (YM2203) synthesis subset

* [JT12](https://github.com/jotego/jt12/tree/aad286de1a7c84f4d19b662b26934b736777b693/hdl)
  files from `cfg/jt03.yaml`, flattened here. See `LICENSE`.
* [JT49](https://github.com/jotego/jt49/tree/947e2e1a5f2d7b21c3f29847f08b49f30dc5153a/hdl)
  SSG dependencies in `jt49/`, see `jt49/LICENSE`.

José Tejada Gómez and contributors. Retain upstream notices and the GPL
terms in the source files. Local changes (2026-12-13): Gowin inference
attributes only: `syn_romstyle="logic"` on the two ROMs in `jt12_logsin.v`
and `jt12_exprom.v`, `syn_srlstyle="distributed_ram"` on `bits` in
`jt12_sh_rst.v`. The classic TurboSound build does not use these files.
