// Noth OS — retire les widgets Noth OS du bureau (avant de les reposer proprement)
desktops().forEach(function (d) {
    d.widgets().forEach(function (w) {
        if (w.type.indexOf("org.nothos.") === 0)
            w.remove();
    });
});
