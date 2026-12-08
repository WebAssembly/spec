.. _binary:

Binary Format
=============

.. _binary-instr:

Instructions
------------

.. _binary-instr-control:

Control Instructions
~~~~~~~~~~~~~~~~~~~~

.. _binary-try:
.. _binary-rethrow:

.. math::
   \begin{array}{@{}llcllll}
   \production{instruction} & \Binstr &::=& \dots \\ &&|&
     \hex{06}~~\X{bt}{:}\Bblocktype~~
       (\X{in}_1{:}\Binstr)^\ast~~ \\&&&
       (\hex{07}~~x{:}\Btagidx~~(\X{in}_2{:}\Binstr)^\ast)^\ast~~ \\&&&
       (\hex{19}~~(\X{in}_3{:}\Binstr)^\ast)^?~~\hex{0B}
       &\Rightarrow& \TRY~\X{bt}~\X{in}_1^\ast~(\CATCH~x~\X{in}_2^\ast)^\ast~
       (\CATCHALL~\X{in}_3^\ast)^?\END \\ &&|&
     \hex{06}~~\X{bt}{:}\Bblocktype~~(\X{in}{:}\Binstr)^\ast~~ \\&&&
       \hex{18}~~l{:}\Blabelidx
       &\Rightarrow& \TRY~\X{bt}~\X{in}^\ast~\DELEGATE~l \\ &&|&
     \hex{09}~~l{:}\Blabelidx &\Rightarrow& \RETHROW~l \\
   \end{array}


.. _binary-module:

Modules
-------

In addition to the decoding rules of the core specification, a binary module is malformed if it contains any legacy exception handling instruction (:math:`\hex{06}` or :math:`\hex{09}`) but does not conform to the binary format of |Wasm30|_ extended with the legacy exception handling instructions above.

.. note::
   This disallows combining legacy exception handling in the same module with any binary-format extensions introduced after |Wasm30|_, including encodings that decode to |Wasm30|_ abstract syntax.

   Standard exception handling constructs from |Wasm30|_ are disallowed in modules using legacy exception handling during :ref:`module validation <valid-module>`.
