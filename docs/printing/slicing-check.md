# スライスの結果を確認する

nook が出力する 3MF を Bambu Studio でスライスした結果はコマンドラインで確認できる。

- 実行ファイルは `/Applications/BambuStudio.app/Contents/MacOS/BambuStudio`
    - `--datadir` に作業用のディレクトリを渡す
    - カレントディレクトリに `result.json` を出力するのでリポジトリの外で実行する
- nook の 3MF をそのまま渡すと終了コード 139 で異常終了する
    - プレートの情報がないため
- 確認用のコピーに次の 2 つを追加するとスライスできる
    - `Metadata/model_settings.config` に `<plate>`（`plater_id` 1、`model_instance` の `object_id`、`instance_id` 0）
    - `3D/3dmodel.model` の `<item>` に `transform="1 0 0 0 1 0 0 0 1 90 90 0"`（ベッドの中央）
- `<item>` の `objectid` は部品が 1 つのとき 3、2 つのとき 4 になる
    - `<plate>` の `object_id` も同じ値にする
- `--slice 0 --outputdir DIR` で `plate_1.gcode` が出力される
- G-code の `; FEATURE:` と `; Z_HEIGHT:` から、高さごとに印刷される要素（壁、インフィル、上面、サポート）が分かる
    - 重さと時間は G-code の末尾にある

プロジェクト設定は 3MF に入っているので、Bambu Studio の画面で開いたときと同じ設定でスライスされる。
