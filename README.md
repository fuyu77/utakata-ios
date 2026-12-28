# Utakata for iOS

## 起動方法

1. Xcodeで `Utakata.xcodeproj` を開きます。
2. スキームに `Utakata`、実行先にiOS 26以降のiPhoneシミュレータを選びます。
3. ⌘Rで実行します。

実機で試す場合は、`Utakata` ターゲットの「Signing & Capabilities」で自分のTeamを指定し、実行先に接続したiPhoneを選びます。

## 画面を作るときの判断基準

書体・色・寸法・操作の定義は [Design.swift](Utakata/Design.swift) を参照。画面ごとに値を写さず、操作の役割に合わせて部品を選ぶ。

| 観点 | 使い分け |
| --- | --- |
| 書体・組版 | 明朝体を基本に、読む歌は [Paper](Utakata/Paper.swift) の縦組み、書く歌は [PoemInput](Utakata/PoemInput.swift) の少し大きな横組みにする。紙面はWebKitの和文フォント名を使い、ルビは本文に比例させる。操作は `Typography.action`、短い案内は `note`。タブは横幅に収まるよう小さめに、メニューは項目自体が主役なので大きめにして、字数に応じて字間を調整する。 |
| 配色 | 通常の操作に `Ink.primary`、見出しなどの補足と未選択タブに `secondary` を使う。取り消せない操作には `.destructive` を指定し、警告色と具体的な動詞を組み合わせる。紙面の「いいね」は件数を読み取れる数字と、状態を示すハートの塗りを残す。 |
| 素材 | 紙面と重なる操作バーは `barSurface()` で一枚のガラスにする。文字が密集するタブの背面だけ白を重ねる。[GlassCapsule](Utakata/GlassCapsule.swift) は内側に素材を重ねず輪郭だけを描く。選択位置には移動する細い輪郭を、単独の主要操作には固定した強い輪郭を使う。 |
| 操作 | 閉じる、鉛筆、ルビなどは `ActionStyle()`。保存・確定や空の一覧からの作歌など、その場の主要な文字ボタンには `ActionStyle(.emphasized)` を使う。タブやメニューも押すと薄くなり、無効時はさらに薄くなる。メニューは遷移直前にも反応が見えるよう短いタップを補う。 |
| 配置 | `ControlLayout` でバーの高さと外側の余白を揃える。アイコンや輪郭より広いタップ領域を確保する。メニューは行全体、タブと確認の選択肢は各区画を押せるようにする。 |
| 確認 | [confirmationModal](Utakata/ConfirmationModal.swift) を画面全体に付ける。問いかけの下に同じ幅の「キャンセル」と決定を置き、文字が収まらないときは同じ順で縦に並べる。一枚の角丸の面を罫線で区切り、選択肢ごとの輪郭は付けない。背景タップと読み上げのエスケープもキャンセルと同じ扱いにし、元の表示と入力状態に戻す。 |

削除確認では、画面側で対象と動詞、実行する処理を渡す。

```swift
.confirmationModal("この短歌を削除しますか？", isPresented: $confirmingDeletion,
                   confirm: "削除する", role: .destructive, action: delete)
```
