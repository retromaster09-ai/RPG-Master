(() => {
  const demoOrigin = 'https://rpg-central.invalid';
  const user = {
    id: '52ccde00-a201-4242-8000-000000000001',
    aud: 'authenticated',
    created_at: '2026-11-01T00:00:00Z',
    app_metadata: {},
    user_metadata: {}
  };
  const campaign = {
    id: '52ccde00-a201-4242-8000-000000000002',
    name: 'Mesa de demonstração',
    created_by: user.id
  };
  const mapId = '52ccde00-a201-4242-8000-000000000003';
  const sample = {
    id: mapId,
    title: 'Vale do Farol',
    image_path: campaign.id + '/' + mapId + '.png',
    published: true
  };
  const maps = new Map([[mapId, sample]]);
  const images = new Map();
  const expires = Math.floor(Date.now() / 1000) + 86400;
  const payload = btoa(JSON.stringify({ sub: user.id, exp: expires }))
    .replaceAll('+', '-').replaceAll('/', '_').replace(/=+$/, '');
  localStorage.setItem('sb-rpg-central-auth-token', JSON.stringify({
    access_token: 'eyJhbGciOiJIUzI1NiJ9.' + payload + '.demonstracao',
    token_type: 'bearer',
    expires_at: expires,
    refresh_token: 'demonstracao',
    user
  }));

  const originalFetch = window.fetch.bind(window);
  const json = (body, status = 200) => new Response(JSON.stringify(body), {
    status,
    headers: { 'content-type': 'application/json' }
  });
  const missing = () => json({ statusCode: '404', error: 'Not Found', message: 'Object not found' }, 404);

  // All simulated API requests stay in this tab. Artwork and fonts load locally.
  window.fetch = async (input, init) => {
    const request = new Request(input, init);
    const url = new URL(request.url);
    if (url.origin === location.origin) return originalFetch(request);
    if (url.origin !== demoOrigin) return json({ message: 'Prévia local' }, 403);

    const path = url.pathname;
    const method = request.method;
    if (path === '/auth/v1/user') return json(user);
    if (path === '/auth/v1/logout') return new Response(null, { status: 204 });
    if (path === '/rest/v1/rpg_campaigns' && method === 'GET') return json([campaign]);
    if (path === '/rest/v1/rpc/rpg_poll_notebook_v3' ||
        path === '/rest/v1/rpc/rpg_read_notebook_v3') {
      return json({ epoch: 0, revision: 1, entries: [] });
    }
    if (path === '/rest/v1/rpg_campaign_maps') {
      if (method === 'GET') return json([...maps.values()]);
      if (method === 'POST') {
        const { title } = await request.json();
        const id = crypto.randomUUID();
        const map = {
          id, title, image_path: campaign.id + '/' + id + '.png', published: false
        };
        maps.set(id, map);
        return json(map, 201);
      }
      if (method === 'PATCH') {
        const id = url.searchParams.get('id')?.replace(/^eq\./, '');
        if (!maps.has(id)) return missing();
        const { published } = await request.json();
        if (published && id !== mapId && !images.has(maps.get(id).image_path)) return missing();
        const map = { ...maps.get(id), published };
        maps.set(id, map);
        return json(map);
      }
    }
    const image = path.match(/^\/storage\/v1\/object\/(?:authenticated\/)?rpg-campaign-maps\/(.+)$/);
    if (image) {
      const file = image[1];
      if (method === 'POST') {
        const contentType = request.headers.get('content-type') ?? '';
        const bytes = contentType.includes('multipart/form-data')
          ? (await request.formData()).get('')
          : await request.blob();
        if (!(bytes instanceof Blob)) return json({ message: 'Imagem inválida' }, 400);
        images.set(file, bytes);
        return json({ Key: 'rpg-campaign-maps/' + file }, 201);
      }
      if (method === 'HEAD') {
        return file === sample.image_path || images.has(file) ? new Response(null) : missing();
      }
      if (file === sample.image_path) {
        return originalFetch(new URL('demo-map.png', document.baseURI));
      }
      if (images.has(file)) {
        return new Response(images.get(file), { headers: { 'content-type': 'image/png' } });
      }
    }
    return missing();
  };
})();
