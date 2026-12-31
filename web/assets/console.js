/* cloudexit console — live-data hydration.
   Fetches data/console.json (written by web/build_snapshot.py) and rewrites
   the scan screen with real analyzer output. On any failure the markup from
   the design kit is left in place and the page-meta line is annotated so it
   is never mistaken for measured data. */

(function () {
  "use strict";

  var usd = function (n) {
    return "$" + Math.round(n).toLocaleString("en-US");
  };

  var gbToTb = function (gb) {
    return (gb / 1024).toFixed(1) + " TB";
  };

  var fill = function (sel, fn) {
    document.querySelectorAll("[data-cx=" + sel + "]").forEach(function (el) {
      fn(el);
    });
  };

  var tableRow = function (finding, sub, count, evidence, impact, cls) {
    var td = function (c, html) {
      return '<td class="' + c + '">' + html + "</td>";
    };
    return (
      "<tr>" +
      td("cell-strong", finding + (sub ? '<div class="row-sub">' + sub + "</div>" : "")) +
      td("mono", count) +
      td("mono st-steel", evidence) +
      td("st-steel" + (cls ? " " + cls : ""), impact) +
      "</tr>"
    );
  };

  fetch("data/console.json")
    .then(function (r) {
      if (!r.ok) throw new Error("no snapshot");
      return r.json();
    })
    .then(function (d) {
      var scan = d.scan;
      var eg = d.egress || {};
      var pct = scan.resources_total
        ? Math.round((scan.proprietary_count / scan.resources_total) * 100)
        : 0;
      var gen = d.generated_at.slice(0, 16).replace("T", " ") + " UTC";

      fill("title", function (el) {
        el.textContent = "Lock-in Scan — " + scan.source;
      });
      fill("meta", function (el) {
        el.textContent =
          "Scan complete · " + scan.resources_total + " resources parsed · " + gen;
      });
      fill("score", function (el) {
        el.innerHTML = pct + "<small>/100</small>";
      });
      fill("score-label", function (el) {
        el.textContent = "Proprietary share";
      });
      fill("verdict", function (el) {
        el.textContent =
          scan.proprietary_count + " of " + scan.resources_total +
          " resources bind to proprietary services — equivalents mapped for all";
      });
      fill("bar", function (el) {
        var on = Math.round((pct / 100) * 12);
        el.setAttribute("aria-label", "Proprietary share " + pct + " out of 100");
        el.innerHTML = Array.from({ length: 12 }, function (_, i) {
          return '<i class="' + (i < on ? "on" : "") + '"></i>';
        }).join("");
      });

      fill("col-evidence", function (el) {
        el.textContent = "Evidence";
      });
      fill("findings", function (el) {
        var html = scan.proprietary_groups
          .map(function (g) {
            return tableRow(
              g.equivalent || g.resource_type,
              g.resource_type + (g.note ? " — " + g.note : ""),
              g.count,
              g.evidence,
              "exit via " + (g.kind || "open equivalent")
            );
          })
          .join("");
        if (scan.portable_count) {
          html += tableRow(
            "Already portable",
            scan.portable_types.map(function (t) {
              return t.resource_type;
            }).join(", "),
            scan.portable_count,
            "—",
            "these resources can exit today",
            "st-ok"
          );
        }
        if (scan.unclassified_count) {
          html += tableRow(
            "No mapping verdict — blind spot",
            scan.unclassified.map(function (u) {
              return u.resource_type;
            }).join(", "),
            scan.unclassified_count,
            "—",
            "audit may be incomplete"
          );
        }
        (scan.skipped_files || []).forEach(function (s) {
          html += tableRow("Unreadable file — skipped", s, "—", "—", "audit may be incomplete");
        });
        el.innerHTML = html;
      });

      fill("estimate-title", function (el) {
        el.textContent = "Exit estimate — " + scan.source;
      });
      fill("figure", function (el) {
        el.textContent = gbToTb(eg.monthly_gb_mean * 12);
      });
      fill("figure-sub", function (el) {
        el.textContent = "metered egress per year";
      });
      fill("spend", function (el) {
        el.textContent = usd(eg.annualized_cost_usd) + "/yr";
      });
      fill("after", function (el) {
        var drop = eg.annualized_cost_usd
          ? Math.round((eg.projected_annual_savings_usd / eg.annualized_cost_usd) * 100)
          : 0;
        el.textContent = "-" + usd(eg.projected_annual_savings_usd) + "/yr (-" + drop + "%)";
      });
      fill("months", function (el) {
        el.textContent = eg.months_observed + " (" + eg.period_range.join(" → ") + ")";
      });
      fill("evidence", function (el) {
        el.textContent = eg.evidence;
      });

      fill("top-exits-title", function (el) {
        el.textContent = "Top locked bindings";
      });
      fill("top-exits", function (el) {
        el.innerHTML = scan.proprietary_groups
          .slice(0, 3)
          .map(function (g) {
            return (
              '<div class="row"><span style="font-size:13px; font-weight:600;">' +
              g.resource_type +
              '</span><span class="v">' +
              g.count + "× " + (g.kind || "binding") +
              "</span></div>"
            );
          })
          .join("");
      });

      fill("command", function (el) {
        el.textContent =
          "cloudexit dossier " + scan.source +
          (eg.source ? " --csv " + eg.source : "") + " --json";
      });
      fill("sb-scan", function (el) {
        el.textContent = "Scan " + scan.resources_total + " resources";
      });
      fill("sb-lockin", function (el) {
        el.textContent = "Proprietary share " + pct + "/100";
      });
      fill("sb-exit", function (el) {
        el.innerHTML = "Exit <span class=\"num\">-" + usd(eg.projected_annual_savings_usd) + "/yr</span>";
      });
    })
    .catch(function () {
      fill("meta", function (el) {
        if (el.textContent.indexOf("representative") === -1) {
          el.textContent += " · representative data";
        }
      });
      var title = document.querySelector("[data-cx=title]");
      if (title && !document.querySelector(".proto-chip")) {
        var chip = document.createElement("span");
        chip.className = "badge proto-chip";
        chip.textContent = "Prototype — sample figures";
        title.insertAdjacentElement("afterend", chip);
      }
    });
})();
