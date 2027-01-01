import assert from "node:assert/strict";
import { evaluarEstabilidad } from "./calc.js";
assert.equal(evaluarEstabilidad({ perfil: "liofilizado_-20", ciclos: 0, diasTranscurridos: 10 }).diasEstimados, 730);
assert.equal(evaluarEstabilidad({ perfil: "solucion_4", solvente: "solucion_bac", ciclos: 5, diasTranscurridos: 30 }).estado, "Revisar / Reemplazar");
console.log("HF Space tests OK");
