/**
 * Motor de planificación de estabilidad de viales en laboratorio.
 * Solo para uso en laboratorio e investigación. No es consejo médico.
 */
export const PERFILES_TEMP = {
  "liofilizado_-20": { label: "Liofilizado a -20 °C", diasBase: 730, riesgoBase: "Bajo" },
  "liofilizado_4":   { label: "Liofilizado a 2–8 °C", diasBase: 180, riesgoBase: "Bajo" },
  "liofilizado_22":  { label: "Liofilizado a 20–25 °C", diasBase: 30, riesgoBase: "Moderado" },
  "solucion_-20":    { label: "Alícuotas en solución a -20 °C", diasBase: 90, riesgoBase: "Bajo" },
  "solucion_4":      { label: "Solución refrigerada a 2–8 °C", diasBase: 28, riesgoBase: "Moderado" },
  "solucion_22":     { label: "Solución a 20–25 °C", diasBase: 2, riesgoBase: "Alto" },
};

export const SOLVENTES = {
  agua_esteril: { nombre: "Agua estéril grado laboratorio", factor: 1.0, nota: "Uso inmediato o alícuotas congeladas." },
  solucion_bac: { nombre: "Agua bacteriostática (0.9% alcohol bencílico)", factor: 1.15, nota: "Conservación refrigerada a 2–8 °C." },
  pbs:          { nombre: "Buffer fosfato salino (PBS pH 7.2)", factor: 0.9, nota: "Evitar precipitación en secuencias hidrofóbicas." },
  dmso:         { nombre: "DMSO anhidro (stock concentrado)", factor: 1.1, nota: "Proteger de humedad y luz; diluir antes de ensayo." },
};

export function evaluarEstabilidad({ perfil = "liofilizado_4", solvente = "solucion_bac", ciclos = 0, diasTranscurridos = 0, proteccionLuz = true } = {}) {
  const p = PERFILES_TEMP[perfil] || PERFILES_TEMP["liofilizado_4"];
  const s = SOLVENTES[solvente] || SOLVENTES["agua_esteril"];
  const esSolucion = perfil.startsWith("solucion_");
  const factorSolvente = esSolucion ? s.factor : 1.0;
  const penalizacionCiclos = Math.max(0.25, 1 - Math.max(0, Number(ciclos) || 0) * 0.12);
  const factorLuz = proteccionLuz ? 1.0 : 0.75;
  const diasEstimados = Math.max(1, Math.round(p.diasBase * factorSolvente * penalizacionCiclos * factorLuz));
  const restantes = diasEstimados - Math.max(0, Number(diasTranscurridos) || 0);
  let estado = "Óptimo";
  if (restantes <= 0 || ciclos >= 5) estado = "Revisar / Reemplazar";
  else if (restantes <= Math.max(3, Math.round(diasEstimados * 0.2)) || ciclos >= 3) estado = "Precaución";
  return {
    perfil: p.label,
    solvente: esSolucion ? s.nombre : "Polvo liofilizado (sin solvente)",
    notaSolvente: esSolucion ? s.nota : "Mantener con desecante y tapa hermética.",
    diasEstimados,
    diasRestantes: restantes,
    estado,
    riesgoCiclos: ciclos >= 4 ? "Alto (dividir en alícuotas)" : ciclos >= 2 ? "Moderado" : "Bajo",
  };
}
