const formatMoney = value => new Intl.NumberFormat("en-ZA", { style: "currency", currency: "ZAR", maximumFractionDigits: 0 }).format(value);

async function getJson(url, options) {
  const response = await fetch(url, options);
  if (response.ok) return response.json();
  throw new Error("Request failed");
}

let staticData = null;

async function loadData() {
  if (staticData) return staticData;
  try {
    staticData = await getJson("/data.json");
  } catch {
    staticData = await getJson("data.json");
  }
  return staticData;
}

function switchView(view) {
  document.querySelectorAll(".view").forEach(el => el.classList.remove("active"));
  document.querySelectorAll(".nav-item").forEach(el => el.classList.remove("active"));
  document.querySelector(`[data-view="${view}"]`).classList.add("active");
  document.getElementById(`${view}-view`).classList.add("active");
  document.getElementById("page-title").textContent = view === "overview" ? "Overview" : "Query explorer";
}

document.querySelectorAll(".nav-item").forEach(button => {
  button.addEventListener("click", () => switchView(button.dataset.view));
});

async function loadOverview() {
  const data = await loadData();
  const overview = data.overview;
  document.getElementById("metric-revenue").textContent = formatMoney(overview.revenue);
  document.getElementById("metric-orders").textContent = overview.orders;
  document.getElementById("metric-customers").textContent = overview.customers;
  document.getElementById("metric-books").textContent = overview.books;

  const category = data.queries.find(query => query.id === 5).result;
  const max = Math.max(...category.rows.map(row => row.revenue));
  document.getElementById("category-chart").innerHTML = category.rows.map(row => `
    <div class="bar-col">
      <div class="bar" style="height:${Math.max(8, row.revenue / max * 100)}%">
        <span class="bar-value">${formatMoney(row.revenue)}</span>
      </div>
      <span class="bar-label">${row.category}</span>
    </div>`).join("");

  const queries = data.queries;
  document.getElementById("question-list").innerHTML = queries.slice(0, 6).map((q, i) => `
    <button class="question" data-query="${q.id}">
      <span class="question-num">${String(i + 1).padStart(2, "0")}</span>
      <span>${q.title.replace(/^Q\d+: /, "")}</span>
    </button>`).join("");
  document.querySelectorAll(".question").forEach(button =>
    button.addEventListener("click", () => {
      switchView("explorer");
      loadQuery(Number(button.dataset.query));
    }));
}

async function loadQuery(id) {
  document.querySelectorAll(".query-button").forEach(el => el.classList.toggle("active", el.dataset.query == id));
  const staticQuery = (await loadData()).queries.find(query => query.id === id);
  document.getElementById("query-number").textContent = `QUERY ${String(id).padStart(2, "0")}`;
  document.getElementById("query-title").textContent = staticQuery.title.replace(/^Q\d+: /, "");
  document.getElementById("sql-editor").value = staticQuery.sql;
  renderResults(staticQuery.result);
  document.getElementById("sql-status").textContent = "Query loaded";
}

function renderResults(data) {
  const table = document.createElement("table");
  table.innerHTML = `<thead><tr>${data.columns.map(col => `<th>${col}</th>`).join("")}</tr></thead>
    <tbody>${data.rows.map(row => `<tr>${data.columns.map(col => `<td>${formatValue(row[col])}</td>`).join("")}</tr>`).join("")}</tbody>`;
  document.getElementById("results").replaceChildren(table);
  document.getElementById("row-count").textContent = `${data.rows.length} row${data.rows.length === 1 ? "" : "s"}`;
}

function formatValue(value) {
  if (typeof value === "number" && String(value).includes(".")) return value.toFixed(2);
  return value ?? "";
}

async function runCustomQuery() {
  const status = document.getElementById("sql-status");
  status.textContent = "Running...";
  status.textContent = "GitHub Pages is read-only. Select a saved query.";
}

async function loadExplorer() {
  const queries = (await loadData()).queries;
  document.getElementById("query-list").innerHTML = queries.map(q => `
    <button class="query-button" data-query="${q.id}">
      <b>${String(q.id).padStart(2, "0")}</b>
      <span>${q.title.replace(/^Q\d+: /, "")}</span>
    </button>`).join("");
  document.querySelectorAll(".query-button").forEach(button =>
    button.addEventListener("click", () => loadQuery(Number(button.dataset.query))));
  document.getElementById("run-button").addEventListener("click", runCustomQuery);
  await loadQuery(1);
}

loadOverview().catch(error => alert(error.message));
loadExplorer().catch(error => alert(error.message));
