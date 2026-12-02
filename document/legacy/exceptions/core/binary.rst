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

In addition to the decoding rules of the core specification, a binary module is malformed if it contains any legacy exception handling instruction (:math:`\hex{06}` or :math:`\hex{09}`) and also uses any of the following binary-format features:

* *Compact Import Section*:

  * Either compact import encoding (:math:`\hex{7F}` or :math:`\hex{7E}` following an empty item name in the import section), regardless of the number of encoded import items (including zero).

.. note::
   Features with abstract syntax constructs are disallowed during :ref:`module validation <valid-module>`.

   It is intended that all future binary-format features added to the core specification will likewise be disallowed in modules that use legacy exception handling.
