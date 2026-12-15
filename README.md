(() => {
  // DO CTRL Q FOR THIS TO WORK (AFTER PASTING)
  document.querySelectorAll("#tab-cloak-overlay, #tc-toast").forEach((el) => el.remove());
  if (window.__cloakObserver) window.__cloakObserver.disconnect();
  if (window.__cloakKeyHandler) {
    window.removeEventListener("keydown", window.__cloakKeyHandler, true);
  }

  // Fallback Classroom-style icon (only used if the gstatic PNG 404s)
  const fallbackIcon = (color) =>
    "data:image/svg+xml;charset=utf-8," +
    encodeURIComponent(
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">` +
        `<rect x="2" y="6" width="44" height="36" rx="6" fill="${color}"/>` +
        `<rect x="8" y="12" width="32" height="24" rx="2.5" fill="#ffffff"/>` +
        `<rect x="8" y="12" width="32" height="3.4" fill="#F4B400"/>` +
        `<circle cx="24" cy="21" r="3.4" fill="#F4B400"/>` +
        `<path d="M17 31c0-3.7 3.1-6.2 7-6.2s7 2.5 7 6.2z" fill="#F4B400"/>` +
      `</svg>`
    );

  const PLACEHOLDER_ICON =
    "data:image/svg+xml;charset=utf-8," +
    encodeURIComponent(
      `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><rect width="24" height="24" rx="4" fill="#cbd5e1"/></svg>`
    );

  const pages = [
    {
      title: "Clever - Portal",
      url: "https://clever.com",
      icon: "https://assets.clever.com/launchpad/c3b930386/favicon.ico?1",
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "https://www.gstatic.com/classroom/ic_product_classroom_32.png",
      fallback: fallbackIcon("#0F9D58"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "https://ssl.gstatic.com/classroom/favicon_blue.png",
      fallback: fallbackIcon("#1A73E8"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "//ssl.gstatic.com/classroom/favicon_black.png",
      fallback: fallbackIcon("#202124"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "https://ssl.gstatic.com/classroom/favicon_orange.png",
      fallback: fallbackIcon("#FF6D00"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "//ssl.gstatic.com/classroom/favicon_cyan.png",
      fallback: fallbackIcon("#00ACC1"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "//ssl.gstatic.com/classroom/favicon_purple.png",
      fallback: fallbackIcon("#8E44AD"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "//ssl.gstatic.com/classroom/favicon_pink.png",
      fallback: fallbackIcon("#E91E63"),
    },
    {
      title: "Home - Classroom",
      url: "https://google.com",
      icon: "//ssl.gstatic.com/classroom/favicon_green.png",
      fallback: fallbackIcon("#0F9D58"),
    },
    {
      title: "Google Docs",
      url: "https://docs.google.com",
      icon: "https://ssl.gstatic.com/docs/documents/images/docs-favicon-2026-v2.ico",
    },
    {
      title: "Zearn - Home",
      url: "https://www.zearn.org",
      icon: "https://webassets.zearn.org/assets/zearn_fav_new.png",
    },
  ];

  const DEFAULT_HEADING = "Tab Cloak";
  let committedHeading = DEFAULT_HEADING;
  const headingHistory = [DEFAULT_HEADING];

  let lockedTitle = null;
  let lockedIcon = null;
  let isApplying = false;

  function applyTabCloak(title, iconUrl) {
    if (isApplying) return;
    isApplying = true;
    lockedTitle = title;
    lockedIcon = iconUrl;

    try {
      if (document.title !== title) {
        document.title = title;
      }

      const head = document.head || document.documentElement;
      const icons = document.querySelectorAll("link[rel*='icon']");
      let hasValidIcon = false;

      icons.forEach((el) => {
        if (el.getAttribute("href") === iconUrl && el.rel === "icon") {
          hasValidIcon = true;
        } else {
          el.remove();
        }
      });

      if (!hasValidIcon && head) {
        const link = document.createElement("link");
        link.rel = "icon";
        link.href = iconUrl;
        head.appendChild(link);
      }
    } finally {
      isApplying = false;
    }
  }

  // Keep the tab title and icon locked even if the site tries to reset them
  window.__cloakObserver = new MutationObserver(() => {
    if (lockedTitle && lockedIcon) {
      applyTabCloak(lockedTitle, lockedIcon);
    }
  });

  if (document.head) {
    window.__cloakObserver.observe(document.head, {
      childList: true,
      subtree: true,
      attributes: true,
      attributeFilter: ["href", "rel"],
    });
  }

  function closeChooser() {
    document.querySelectorAll("#tab-cloak-overlay").forEach((el) => el.remove());
  }

  function placeCaretAtEnd(el) {
    try {
      const range = document.createRange();
      range.selectNodeContents(el);
      range.collapse(false);
      const sel = window.getSelection();
      if (sel) {
        sel.removeAllRanges();
        sel.addRange(range);
      }
    } catch (_) {}
  }

  // Small transient toast so Ctrl+M gives visible feedback
  function showToast(msg) {
    document.querySelectorAll("#tc-toast").forEach((el) => el.remove());
    const toast = document.createElement("div");
    toast.id = "tc-toast";
    toast.textContent = msg;
    toast.style.cssText = [
      "position:fixed",
      "top:20px",
      "left:50%",
      "transform:translateX(-50%)",
      "z-index:2147483647",
      "padding:10px 18px",
      "background:#0f172a",
      "color:#ffffff",
      "font-family:system-ui,-apple-system,sans-serif",
      "font-size:13px",
      "font-weight:600",
      "border-radius:8px",
      "box-shadow:0 8px 24px rgba(0,0,0,0.3)",
      "pointer-events:none",
      "opacity:0",
      "transition:opacity 0.15s",
    ].join(";");
    (document.body || document.documentElement).appendChild(toast);
    requestAnimationFrame(() => {
      toast.style.opacity = "1";
    });
    setTimeout(() => {
      toast.style.opacity = "0";
      setTimeout(() => toast.remove(), 200);
    }, 1500);
  }

  // ---------- Shared card builder (used by renderer AND Ctrl+M) ----------
  function makeCard(item, list) {
    const card = document.createElement("div");
    card.style.cssText = [
      "display:flex",
      "align-items:center",
      "justify-content:space-between",
      "gap:12px",
      "padding:14px 16px",
      "background:#ffffff",
      "border:1px solid #cbd5e1",
      "border-radius:10px",
    ].join(";");

    const info = document.createElement("div");
    info.style.cssText = "display:flex;align-items:center;gap:12px;min-width:0;";

    const img = document.createElement("img");
    img.src = item.icon;
    img.alt = "";
    img.width = 24;
    img.height = 24;
    img.style.cssText = "width:24px;height:24px;border-radius:4px;flex-shrink:0;";
    img.onerror = () => {
      if (item.fallback) {
        img.src = item.fallback;
      } else {
        img.onerror = null;
        img.src = PLACEHOLDER_ICON;
      }
    };

    const label = document.createElement("span");
    label.textContent = item.title;
    label.contentEditable = "true";
    label.spellcheck = false;
    label.title = "Click to edit this title";
    label.style.cssText =
      "font-size:15px;font-weight:600;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;outline:none;";

    label.addEventListener("input", () => {
      const v = label.textContent.replace(/\s+/g, " ").trim();
      if (v) item.title = v;
    });

    label.addEventListener("blur", () => {
      const v = label.textContent.replace(/\s+/g, " ").trim();
      if (v) {
        item.title = v;
        label.textContent = v;
      } else {
        label.textContent = item.title;
      }
    });

    label.addEventListener("keydown", (e) => {
      if (e.key === "Enter") {
        e.preventDefault();
        label.blur();
      }
    });

    info.append(img, label);

    const actions = document.createElement("div");
    actions.style.cssText = "display:flex;gap:8px;flex-shrink:0;";

    const tabOnlyBtn = document.createElement("button");
    tabOnlyBtn.type = "button";
    tabOnlyBtn.textContent = "Tab Only";
    tabOnlyBtn.style.cssText = [
      "padding:8px 12px",
      "font-size:13px",
      "font-weight:600",
      "color:#0f172a",
      "background:#e2e8f0",
      "border:none",
      "border-radius:6px",
      "cursor:pointer",
    ].join(";");
    tabOnlyBtn.addEventListener("click", (e) => {
      e.preventDefault();
      e.stopPropagation();
      closeChooser();
      applyTabCloak(item.title, item.icon);
    });

    const goBtn = document.createElement("button");
    goBtn.type = "button";
    goBtn.textContent = "Open Site";
    goBtn.style.cssText = [
      "padding:8px 12px",
      "font-size:13px",
      "font-weight:600",
      "color:#ffffff",
      "background:#2563eb",
      "border:none",
      "border-radius:6px",
      "cursor:pointer",
    ].join(";");
    goBtn.addEventListener("click", (e) => {
      e.preventDefault();
      e.stopPropagation();
      closeChooser();
      applyTabCloak(item.title, item.icon);
      if (item.url) window.location.href = item.url;
    });

    actions.append(tabOnlyBtn, goBtn);
    card.append(info, actions);
    list.appendChild(card);
    return card;
  }

  // ---------- Ctrl+M action: snapshot current tab as a slot ----------
  function captureCurrentAsSlot() {
    // 1. Grab the favicon link currently associated with the page
    let faviconHref = "";
    const iconLinks = document.querySelectorAll("link[rel*='icon']");
    for (const link of iconLinks) {
      const href = link.getAttribute("href") || link.href;
      if (href) {
        faviconHref = href;
        break;
      }
    }

    // Resolve relative / protocol-relative URLs to absolute
    if (faviconHref) {
      try {
        faviconHref = new URL(faviconHref, location.href).href;
      } catch (_) {}
    }

    // Fallback: Google's favicon service for the current hostname
    if (!faviconHref) {
      faviconHref =
        "https://www.google.com/s2/favicons?domain=" +
        encodeURIComponent(location.hostname || "") +
        "&sz=64";
    }

    // 2. Grab the page's current heading (document.title)
    const title =
      (document.title || location.hostname || "New Slot").replace(/\s+/g, " ").trim() ||
      "New Slot";
    const url = location.href;

    // 3. Add it as a new slot
    const newItem = { title, url, icon: faviconHref };
    pages.push(newItem);

    // 4. Use it — apply the slot to the tab right now
    applyTabCloak(newItem.title, newItem.icon);

    // 5. If the overlay is open, append the card live
    const list = document.querySelector("#tab-cloak-overlay [data-tc-list]");
    if (list) {
      const card = makeCard(newItem, list);
      try {
        card.scrollIntoView({ behavior: "smooth", block: "nearest" });
      } catch (_) {}
    }

    showToast("Slot saved: " + title);
  }

  function renderChooser() {
    if (document.getElementById("tab-cloak-overlay")) {
      closeChooser();
      return;
    }

    const overlay = document.createElement("div");
    overlay.id = "tab-cloak-overlay";
    overlay.style.cssText = [
      "position:fixed",
      "inset:0",
      "z-index:2147483647",
      "background:#f8fafc",
      "color:#0f172a",
      "font-family:system-ui,-apple-system,sans-serif",
      "display:flex",
      "flex-direction:column",
      "align-items:center",
      "padding:24px",
      "overflow-y:auto",
    ].join(";");

    const content = document.createElement("div");
    content.style.cssText = [
      "width:100%",
      "max-width:440px",
      "margin:auto 0",
      "display:flex",
      "flex-direction:column",
      "gap:16px",
      "flex-shrink:0",
    ].join(";");

    /* ----- Editable heading row ----- */
    const headingRow = document.createElement("div");
    headingRow.style.cssText =
      "width:100%;display:flex;align-items:center;justify-content:space-between;gap:12px;";

    const heading = document.createElement("div");
    heading.textContent = committedHeading;
    heading.contentEditable = "true";
    heading.spellcheck = false;
    heading.title = "Click to edit heading";
    heading.setAttribute("data-tc-heading", "");
    heading.style.cssText =
      "flex:1;min-width:0;font-size:20px;font-weight:700;outline:none;border-bottom:1px dashed transparent;";

    heading.addEventListener("focus", () => {
      heading.style.borderBottomColor = "#cbd5e1";
    });

    heading.addEventListener("blur", () => {
      const v = heading.textContent.replace(/\s+/g, " ").trim();
      const newVal = v || committedHeading;
      heading.textContent = newVal;
      heading.style.borderBottomColor = "transparent";
      if (newVal !== committedHeading) {
        committedHeading = newVal;
        headingHistory.push(newVal);
        if (headingHistory.length > 30) headingHistory.shift();
      }
    });

    heading.addEventListener("keydown", (e) => {
      if (e.key === "Enter") {
        e.preventDefault();
        heading.blur();
      }
    });

    const headingActions = document.createElement("div");
    headingActions.style.cssText =
      "display:flex;align-items:center;gap:8px;flex-shrink:0;";

    const revertBtn = document.createElement("button");
    revertBtn.type = "button";
    revertBtn.textContent = "↺";
    revertBtn.title = "Revert heading";
    revertBtn.style.cssText = [
      "width:28px",
      "height:28px",
      "line-height:1",
      "font-size:15px",
      "cursor:pointer",
      "border:1px solid #cbd5e1",
      "border-radius:7px",
      "background:#ffffff",
      "color:#475569",
    ].join(";");
    revertBtn.addEventListener("mouseenter", () => {
      revertBtn.style.background = "#e2e8f0";
    });
    revertBtn.addEventListener("mouseleave", () => {
      revertBtn.style.background = "#ffffff";
    });
    revertBtn.addEventListener("mousedown", (e) => e.preventDefault());
    revertBtn.addEventListener("click", (e) => {
      e.preventDefault();
      e.stopPropagation();
      const currentText = heading.textContent.replace(/\s+/g, " ").trim();
      if (currentText !== committedHeading) {
        heading.textContent = committedHeading;
      } else if (headingHistory.length > 1) {
        headingHistory.pop();
        committedHeading = headingHistory[headingHistory.length - 1];
        heading.textContent = committedHeading;
      }
      if (document.activeElement !== heading) heading.focus();
      placeCaretAtEnd(heading);
    });

    const hotkeyHint = document.createElement("span");
    hotkeyHint.textContent = "Ctrl+Q · Ctrl+M";
    hotkeyHint.style.cssText = "font-size:12px;font-weight:600;color:#64748b;";

    headingActions.append(revertBtn, hotkeyHint);
    headingRow.append(heading, headingActions);
    content.appendChild(headingRow);

    /* ----- Cards ----- */
    const list = document.createElement("div");
    list.setAttribute("data-tc-list", "");
    list.style.cssText = "display:flex;flex-direction:column;gap:12px;width:100%;";

    pages.forEach((item) => makeCard(item, list));
    content.appendChild(list);

    /* ----- Add Slot form ----- */
    const inputStyle = [
      "width:100%",
      "padding:9px 11px",
      "font-family:inherit",
      "font-size:13px",
      "color:#0f172a",
      "background:#f8fafc",
      "border:1px solid #cbd5e1",
      "border-radius:7px",
      "outline:none",
    ].join(";");

    const addSlotWrap = document.createElement("div");
    addSlotWrap.style.cssText = "width:100%;display:flex;flex-direction:column;gap:8px;";

    const addSlotBtn = document.createElement("button");
    addSlotBtn.type = "button";
    addSlotBtn.textContent = "＋ Add Slot";
    addSlotBtn.style.cssText = [
      "width:100%",
      "padding:11px 14px",
      "font-family:inherit",
      "font-size:13px",
      "font-weight:600",
      "color:#2563eb",
      "background:#ffffff",
      "border:1px dashed #93c5fd",
      "border-radius:10px",
      "cursor:pointer",
    ].join(";");
    addSlotBtn.addEventListener("mouseenter", () => {
      addSlotBtn.style.background = "#eff6ff";
    });
    addSlotBtn.addEventListener("mouseleave", () => {
      addSlotBtn.style.background = "#ffffff";
    });

    const showAddForm = () => {
      addSlotWrap.innerHTML = "";

      const form = document.createElement("div");
      form.style.cssText = [
        "display:flex",
        "flex-direction:column",
        "gap:8px",
        "padding:14px",
        "background:#ffffff",
        "border:1px solid #cbd5e1",
        "border-radius:10px",
      ].join(";");

      const formTitle = document.createElement("div");
      formTitle.textContent = "New Slot";
      formTitle.style.cssText = "font-size:13px;font-weight:700;color:#0f172a;";

      const iconIn = document.createElement("input");
      iconIn.type = "text";
      iconIn.placeholder = "Favicon URL (e.g. https://example.com/favicon.ico)";
      iconIn.spellcheck = false;
      iconIn.style.cssText = inputStyle;

      const titleIn = document.createElement("input");
      titleIn.type = "text";
      titleIn.placeholder = "Tab title (e.g. Home - Classroom)";
      titleIn.spellcheck = false;
      titleIn.style.cssText = inputStyle;

      const urlIn = document.createElement("input");
      urlIn.type = "text";
      urlIn.placeholder = "Target URL (optional, default https://google.com)";
      urlIn.spellcheck = false;
      urlIn.style.cssText = inputStyle;

      const btnRow = document.createElement("div");
      btnRow.style.cssText =
        "display:flex;gap:8px;justify-content:flex-end;margin-top:4px;";

      const cancelBtn = document.createElement("button");
      cancelBtn.type = "button";
      cancelBtn.textContent = "Cancel";
      cancelBtn.style.cssText = [
        "padding:8px 14px",
        "font-family:inherit",
        "font-size:13px",
        "font-weight:600",
        "color:#0f172a",
        "background:#e2e8f0",
        "border:none",
        "border-radius:6px",
        "cursor:pointer",
      ].join(";");

      const confirmBtn = document.createElement("button");
      confirmBtn.type = "button";
      confirmBtn.textContent = "Add";
      confirmBtn.style.cssText = [
        "padding:8px 14px",
        "font-family:inherit",
        "font-size:13px",
        "font-weight:600",
        "color:#ffffff",
        "background:#2563eb",
        "border:none",
        "border-radius:6px",
        "cursor:pointer",
      ].join(";");

      const resetForm = () => {
        addSlotWrap.innerHTML = "";
        addSlotWrap.appendChild(addSlotBtn);
      };

      const submit = () => {
        const icon = iconIn.value.trim();
        const title = titleIn.value.trim() || "New Slot";
        const url = urlIn.value.trim() || "https://google.com";

        if (!icon) {
          iconIn.focus();
          iconIn.style.borderColor = "#ef4444";
          return;
        }

        const newItem = { title, url, icon };
        pages.push(newItem);

        const newCard = makeCard(newItem, list);

        resetForm();
        setTimeout(() => {
          try {
            newCard.scrollIntoView({ behavior: "smooth", block: "nearest" });
          } catch (_) {}
        }, 0);
      };

      confirmBtn.addEventListener("click", submit);
      cancelBtn.addEventListener("click", resetForm);

      [iconIn, titleIn, urlIn].forEach((inp) => {
        inp.addEventListener("input", () => {
          if (inp === iconIn) inp.style.borderColor = "#cbd5e1";
        });
        inp.addEventListener("keydown", (e) => {
          if (e.key === "Enter") {
            e.preventDefault();
            submit();
          } else if (e.key === "Escape") {
            e.preventDefault();
            resetForm();
          }
        });
      });

      btnRow.append(cancelBtn, confirmBtn);
      form.append(formTitle, iconIn, titleIn, urlIn, btnRow);
      addSlotWrap.appendChild(form);
      iconIn.focus();
    };

    addSlotBtn.addEventListener("click", showAddForm);
    addSlotWrap.appendChild(addSlotBtn);
    content.appendChild(addSlotWrap);

    overlay.appendChild(content);
    (document.body || document.documentElement).appendChild(overlay);
  }

  window.__cloakKeyHandler = (event) => {
    if (!event.ctrlKey || event.metaKey || event.altKey) return;

    const isQ = event.code === "KeyQ" || (event.key && event.key.toLowerCase() === "q");
    const isM = event.code === "KeyM" || (event.key && event.key.toLowerCase() === "m");

    if (isQ) {
      event.preventDefault();
      event.stopPropagation();
      renderChooser();
      return;
    }

    if (isM) {
      // Let text inputs handle Ctrl+M themselves (avoids surprising input behavior)
      const active = document.activeElement;
      if (active && (active.tagName === "INPUT" || active.tagName === "TEXTAREA")) {
        return;
      }
      event.preventDefault();
      event.stopPropagation();
      captureCurrentAsSlot();
    }
  };

  window.addEventListener("keydown", window.__cloakKeyHandler, true);
})();



