import assert from "node:assert/strict";
import { evaluarEstabilidad } from "./engine.js";
assert.ok(evaluarEstabilidad({ perfil: "solucion_4", solvente: "agua_esteril", ciclos: 1, diasTranscurridos: 5 }).diasEstimados > 0);
console.log("Firefox ext tests OK");
