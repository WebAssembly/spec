.. _intro:

Introduction
============

This document describes an extension of the official WebAssembly standard
developed by its `W3C Community Group <https://www.w3.org/community/webassembly/>`_ with additional instructions for exception handling.
These instructions were never standardized and are deprecated, but they may still be available in some engines, especially in web browsers.

To aid deprecation, modules using legacy exception handling instructions are restricted to |Wasm30|_ without standard exception handling types or instructions, as specified under :ref:`module validation <valid-module>`, :ref:`binary modules <binary-module>`, and :ref:`text modules <text-module>`.
