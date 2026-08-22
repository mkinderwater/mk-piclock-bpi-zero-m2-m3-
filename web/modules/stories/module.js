import {audioTrackFacts, formatAudioBytes} from '/assets/js/audio-library.js?v=1.9.18-bpi-m2-zero-r23';

const MAX_STORY_UPLOAD_FILES = 14;
const MAX_STORY_FILE_BYTES = 256 * 1024 * 1024;
const MAX_STORY_BATCH_BYTES = 500 * 1024 * 1024;

export async function mount(ctx) {
    let importTimer = null;

    const renderStatus = status => {
        if (!status) return;
        const enabled = Boolean(status.story_mode_enabled);
        ctx.setText('#story-mode-status', enabled ? 'Enabled' : 'Disabled');
        const introText = String(status.story_message || 'STORY MODE!').trim() || 'STORY MODE!';
        const current = status.story_intro_active
            ? `Intro: ${introText}`
            : (status.story_playing
                ? ([status.audio_title, status.audio_artist].filter(Boolean).join(' - ') || status.audio_file || 'Playing')
                : 'None');
        ctx.setText('#story-current', current);
        const toggle = ctx.$('#story-enabled');
        if (toggle) toggle.checked = enabled;
        ctx.setValue('#story-enabled-value', enabled ? 1 : 0);
        ctx.setValue('#story-volume', status.story_volume ?? 55);
        ctx.setText('#story-volume-value', `${status.story_volume ?? 55}%`);
        ctx.setValue('#story-message', status.story_message || 'STORY MODE!');
    };

    const refreshSummary = async () => {
        try {
            const data = await ctx.json('/api/v1/assets/stories/summary');
            const total = Number(data.total || 0);
            const unplayed = Number(data.unplayed_count || 0);
            ctx.setText('#story-count', total ? `${unplayed} of ${total}` : 'None');
            return data;
        } catch (_) {
            ctx.setText('#story-count', 'Unavailable');
            return null;
        }
    };

    const refreshLibrary = async () => {
        const openDetails = new Set(Array.from(ctx.$$('#story-list details.file-details[open][data-story-details]') || []).map(x => x.dataset.storyDetails).filter(Boolean));
        try {
            const data = await ctx.json('/api/v1/assets/stories');
            const tracks = data.tracks || [];
            ctx.$('#story-list').innerHTML = tracks.length ? tracks.map(track => {
                const facts = audioTrackFacts(track, {channels:false, layer:false});
                const label = track.display || track.title || track.file;
                return `<div class="mini-card media-library-card">
                    <div class="media-library-details">
                        <div class="font-name">${ctx.html(track.title || track.file)}</div>
                        ${track.artist ? `<div class="media-library-artist">${ctx.html(track.artist)}</div>` : ''}
                        ${(facts.length || track.id3) ? `<details class="file-details" data-story-details="${ctx.html(track.file)}"><summary>Story details</summary>
                            ${facts.length ? `<div class="media-library-facts">${facts.map(v => `<span>${ctx.html(v)}</span>`).join('')}</div>` : ''}
                            <div class="small muted media-library-file">${ctx.html(track.file)}${track.id3 ? ' · ID3 tags' : ''}</div></details>` : `<div class="small muted media-library-file">${ctx.html(track.file)}</div>`}
                    </div>
                    <div class="media-library-actions">
                        <button class="btn ok small-btn" type="button" data-story-play="${ctx.html(track.file)}" data-story-label="${ctx.html(label)}">Play</button>
                        <button class="btn small-btn" type="button" data-story-stop>Stop</button>
                        <button class="btn danger small-btn" type="button" data-story-delete="${ctx.html(track.file)}" data-story-label="${ctx.html(label)}">Delete</button>
                    </div></div>`;
            }).join('') : '<div class="empty-state">No story MP3 files yet.</div>';
            Array.from(ctx.$$('#story-list details.file-details[data-story-details]') || []).forEach(d => { if (openDetails.has(d.dataset.storyDetails)) d.open = true; });
        } catch (_) {
            ctx.$('#story-list').innerHTML = '<div class="empty-state error-state">Could not load stories.</div>';
            const count = ctx.$('#story-count');
            if (count && /Loading/i.test(count.textContent || '')) count.textContent = 'Unavailable';
        }
    };

    const refreshImport = async (mode = '') => {
        try {
            const suffix = mode ? `?${mode}=1` : '';
            const data = await ctx.json(`/api/v1/assets/stories/import${suffix}`);
            const active = Boolean(data.active), total = Number(data.total || 0), processed = Number(data.processed || 0), failed = Number(data.failed || 0), waiting = Number(data.waiting || 0), currentProgress = Number(data.progress || 0);
            const completed = processed + failed;
            const overall = total ? Math.min(100, Math.max(0, ((completed + (active ? currentProgress / 100 : 0)) / total) * 100)) : 0;
            const card = ctx.$('#story-import-card');
            if (card) {
                card.classList.toggle('hidden', !active && total === 0 && waiting === 0 && failed === 0);
                card.classList.remove('processing','complete','failed');
                if (active) card.classList.add('processing'); else if (failed) card.classList.add('failed'); else if (total > 0 && waiting === 0) card.classList.add('complete');
            }
            ctx.setText('#story-import-status', active ? 'Processing stories' : (waiting ? 'Stories ready' : (failed ? 'Story processing complete' : 'Story uploads')));
            ctx.setText('#story-import-position', active ? `Processing ${Math.min(completed + 1, total)} of ${total}` : (waiting ? `${waiting} ready` : (total ? `${processed} of ${total} complete` : 'No uploads')));
            const bar = ctx.$('#story-import-bar'); if (bar) bar.value = overall;
            ctx.setText('#story-import-progress', total ? `${Math.round(overall)}% overall` : '0%');
            ctx.setText('#story-import-current', data.current_file ? `${data.current_file} · ${currentProgress}%` : (waiting ? `${waiting} stor${waiting === 1 ? 'y' : 'ies'} waiting to be processed.` : 'No story processing in progress.'));
            const failures = Array.isArray(data.failures) ? data.failures : [];
            const list = ctx.$('#story-import-failures');
            if (list) {
                list.classList.toggle('hidden', failures.length === 0);
                list.innerHTML = failures.map(item => `<div class="small job-error"><strong>${ctx.html(item.file || 'Unknown file')}</strong> · ${ctx.html(item.error || 'Processing failed')}</div>`).join('');
            }
            if (!active && total > 0 && waiting === 0) ctx.setText('#story-import-position', failed ? `${processed} processed · ${failed} failed · ${total} total` : `${processed} processed · ${total} total`);
            const button = ctx.$('#process-story-import');
            if (button) { button.hidden = active || waiting === 0; button.disabled = active || waiting === 0; button.textContent = `Process ${waiting} stor${waiting === 1 ? 'y' : 'ies'}`; }
            if (active) { clearTimeout(importTimer); importTimer = setTimeout(async () => { await refreshImport(); await Promise.all([refreshSummary(), refreshLibrary()]); }, 2000); }
            return data;
        } catch (_) { ctx.setText('#story-import-status', 'Unavailable'); return null; }
    };

    const files = () => Array.from(ctx.$('#story-files')?.files || []);
    const updateSelection = () => {
        const selected = files(), summary = ctx.$('#story-selection-summary'); if (!summary) return;
        if (!selected.length) { summary.textContent = 'No stories selected.'; return; }
        const bytes = selected.reduce((a,f) => a + (Number(f.size)||0), 0), formatted = formatAudioBytes(bytes);
        summary.textContent = `${selected.length} stor${selected.length === 1 ? 'y' : 'ies'} selected${formatted ? ` · ${formatted}` : ''}.`;
    };

    ctx.on('change', '#story-enabled', (_, checkbox) => ctx.setValue('#story-enabled-value', checkbox.checked ? 1 : 0));
    ctx.on('input', '#story-volume', (_, slider) => ctx.setText('#story-volume-value', `${slider.value}%`));
    ctx.on('change', '#story-files', updateSelection);

    ctx.on('submit', '#story-upload-form', async (event, form) => {
        event.preventDefault(); const selected = files(); const button = event.submitter || form.querySelector('[type="submit"]');
        if (!selected.length || selected.length > MAX_STORY_UPLOAD_FILES) { ctx.notice('Select between 1 and 14 MP3 files.', 'warn', 3000); return; }
        if (selected.some(f => Number(f.size) > MAX_STORY_FILE_BYTES) || selected.reduce((a,f)=>a+(Number(f.size)||0),0) > MAX_STORY_BATCH_BYTES) { ctx.notice('Story upload batch is too large.', 'warn', 4000); return; }
        try {
            await ctx.update(form.action, {method:'POST', body:new FormData(form), button, busyText:'Uploading stories...', done:'Stories staged', errorText:'Stories could not be uploaded', refreshStatus:false});
            form.reset(); updateSelection(); await refreshImport();
        } catch (_) {}
    });

    const introNotice = () => `Story Mode: ${String(ctx.$('#story-message')?.value || ctx.status.get()?.story_message || 'STORY MODE!').trim() || 'STORY MODE!'}`;
    ctx.on('click', '#play-random-story', async (_, button) => { try { await ctx.clock('play-story', {}, button, {busyText:'Choosing a story...', done:introNotice(), doneTimeout:3000, errorText:'A story could not be started'}); renderStatus(ctx.status.get()); await Promise.all([refreshSummary(), refreshLibrary()]); } catch (_) {} });
    ctx.on('click', '[data-story-play]', async (_, button) => { const label=button.dataset.storyLabel||button.dataset.storyPlay; try { await ctx.clock('play-story',{file:button.dataset.storyPlay},button,{busyText:`Starting ${label}...`,done:introNotice(),doneTimeout:3000,errorText:`${label} could not be played`}); renderStatus(ctx.status.get()); await Promise.all([refreshSummary(), refreshLibrary()]); } catch (_) {} });
    ctx.on('click', '[data-story-stop]', async (_, button) => { try { await ctx.clock('stop', {}, button); renderStatus(ctx.status.get()); } catch (_) {} });

    ctx.on('click', '#scan-story-uploads', async (_, button) => { try { button.disabled=true; const card=ctx.$('#story-import-card'); if(card) card.classList.remove('hidden'); ctx.setText('#story-import-status','Scanning uploads'); const data=await refreshImport('scan'); const waiting=Number(data?.waiting||0); ctx.notice(waiting ? `${waiting} stor${waiting===1?'y':'ies'} ready to process.` : 'No story uploads found.', waiting?'ok':'warn',3000); } finally { button.disabled=false; } });
    ctx.on('click', '#process-story-import', async (_, button) => { try { button.disabled=true; button.hidden=true; ctx.setText('#story-import-status','Starting story processing'); await refreshImport('start'); clearTimeout(importTimer); importTimer=setTimeout(async()=>{await refreshImport(); await Promise.all([refreshSummary(), refreshLibrary()]);},250); } catch (_) { button.disabled=false; button.hidden=false; } });

    ctx.on('click', '[data-story-delete]', async (_, button) => { const file=button.dataset.storyDelete,label=button.dataset.storyLabel||file; if(!confirm(`Delete ${label}?`)) return; try { await ctx.update('/api/v1/assets/stories/delete',{method:'POST',body:new URLSearchParams({file,format:'json'}),button,busyText:`Deleting ${label}...`,done:`${label} deleted`,errorText:`${label} could not be deleted`}); await Promise.all([refreshSummary(), refreshLibrary()]); } catch (_) {} });
    ctx.on('click', '#reset-story-history', async (_, button) => { if(!confirm('Reset story play history? All stories will become eligible for random playback again.')) return; try { await ctx.clock('reset-story-history',{},button,{busyText:'Resetting play history...',done:'Story play history reset',errorText:'Story play history could not be reset'}); await Promise.all([refreshSummary(), refreshLibrary()]); } catch (_) {} });
    ctx.on('click', '#delete-all-stories', async (_, button) => { if(!confirm('Delete ALL story MP3 files?')) return; try { await ctx.update('/api/v1/assets/stories/delete-all',{method:'POST',body:new URLSearchParams({format:'json'}),button,busyText:'Deleting all stories...',done:'All stories deleted',errorText:'Story library could not be cleared'}); await Promise.all([refreshSummary(), refreshLibrary()]); } catch (_) {} });

    const refresh = async () => { const [statusResult] = await Promise.allSettled([ctx.status.refresh(), refreshSummary(), refreshLibrary(), refreshImport()]); if(statusResult.status==='fulfilled') renderStatus(statusResult.value || ctx.status.get()); };
    ctx.status.subscribe(renderStatus); await refresh();
    return {refresh, unmount(){ if(importTimer) clearTimeout(importTimer); }};
}
