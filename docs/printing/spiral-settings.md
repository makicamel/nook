# スパイラルを使ったあとに残る設定

Bambu Studio でスパイラルをオンにすると次の 3 つが書き換わり、オフに戻しても元に戻らない。

- `wall_loops` が 1
- `top_shell_layers` が 0
- `sparse_infill_density` が 0%

プロジェクト設定のない 3MF は形のみが読み込まれ、書いていない項目は Bambu Studio の画面に残っている値で印刷される。hat_shelf はこの状態で印刷され、外壁 1 周の殻になった。

nook の 3MF はプロジェクト設定（機種、プロセス、造形プレート、フィラメント）を持つので、開くたびにプロセスが標準の値に戻る。

- スパイラルのような全体の設定は `plate_settings` に書く
- プロジェクト設定の値は `ruby tools/presets.rb` でインストールされた Bambu Studio のプリセットから作る
    - Bambu Studio を更新したら作り直す
- 印刷が失敗した原因は写真と 3MF を調べてから伝える
