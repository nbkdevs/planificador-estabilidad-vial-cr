import { evaluarEstabilidad } from "./engine.js";
function render() {
  const r = evaluarEstabilidad({
    perfil: document.getElementById("perfil").value,
    solvente: document.getElementById("solvente").value,
    ciclos: Number(document.getElementById("ciclos").value),
    diasTranscurridos: Number(document.getElementById("dias").value),
  });
  document.getElementById("res").innerHTML =
    "<strong>Estado:</strong> " + r.estado + "<br>" +
    "<strong>Ventana estimada:</strong> " + r.diasEstimados + " días<br>" +
    "<strong>Días restantes:</strong> " + r.diasRestantes + " días<br>" +
    "<strong>Ciclos:</strong> " + r.riesgoCiclos;
}
["perfil","solvente","ciclos","dias"].forEach(id => {
  document.getElementById(id).addEventListener("input", render);
  document.getElementById(id).addEventListener("change", render);
});
render();
