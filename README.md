# [Ruby on Rails Tutorial 第2章](https://railstutorial.jp/chapters/toy_app?version=7.0#cha-a_toy_app) 学習用リポジトリ
第7版を元に学習を進めるが、ruby 3.4.2, rails 8.1.2(取り組み時点での最新版)を使用する。
以下の内容は、予習の及び上記の変更・その他に伴う変更点の記録とします。

## [1. 骨組みを作成](https://railstutorial.jp/chapters/toy_app?version=7.0#sec-planning_the_application)

`rails new`でアプリケーションの骨組みを生成します。

**Directory: `~/environment/`**
```bash
$ cd ~/environment
# アプリケーションの新規作成。実行時の最新バージョン8.1.2を指定して実行。
#$ rails _7.0.4.3_ new toy_app
$ rails _8.1.2_ new toy_app
$ cd toy_app/
```

<details><summary>Gemfile（ジェムファイル）のセットアップ</summary>

以下をやろうと思ったが、今回はデプロイしないことにしたので手順をスキップ。

Render（レンダー）へのデプロイを見据え、Turso（クラウド上のSQLite）用のアダプターと、Ruby 3.4以降で標準ライブラリから外れた `csv`（Comma-Separated Values：カンマ区切り値）を追加します。
<sup>本来の[Gemリスト2.1](https://railstutorial.jp/chapters/toy_app?version=7.0#code-demo_gemfile_sqlite_version_redux)</sup>

**File: `Gemfile`**
```ruby
# Turso (LibSQL) を使うためのアダプターを追加。
gem "libsql"
# Ruby 3.4 以降で必要になったため追加。
gem "csv"
```

rubyのバージョンは`.ruby-version`で確認できます。
**File: `.ruby-version`**
```bash
3.4.2
```
#### 生成AI(Gemini)からのアドバイス

Geminiは、以下のアドバイスを提供しています。

* 骨組みを作成
Rails 8の rails new:  
Rails 8ではデフォルトのデータベースがSQLite3であり、さらに「Solid Cable」「Solid Cache」「Solid Queue」といった新しい仕組みが導入されています。そのまま rails new すると、Render等のPaaSで動かす際に設定が少し複雑になる場合がありますが、学習用であればまずはそのまま進めて問題ありません。

* Turso/libsql の導入:  
gem "libsql" を追加されていますが、Rails 8では標準の sqlite3 ジェムがすでに高性能化しています。もしTursoを使う場合は、config/database.yml のアダプター設定を libsql に書き換える必要がある点に注意してください。

</details>

### 依存関係のインストールとプラットフォーム対応
`bundle install`（バンドル インストール）を実行します。また、Render（Linux環境）で動作させるために、実行プラットフォームをロックファイルに追加します。

**Directory: `toy_app/`**
```bash
$ bundle install
# 開発環境（M2 Mac等）以外のプラットフォーム（x86_64-linux）でも動くように設定を追加。
$ bundle lock --add-platform x86_64-linux
```

### サーバーの起動とGit管理
ローカル環境で動作確認を行い、GitHubへプッシュします。

ローカルのWebサーバーをターミナルの別タブで実行しておくことで、アプリが実行されていることを確認しながら作業できます。

**Directory: `toy_app/`**
```bash
# server（サーバー）を起動し、ブラウザで動作を確認します。
$ bin/rails server
```
`http://localhost:3000` にアクセスして、動作を確認します。

```bash
# Gitによるバージョン管理の開始
# $ git init `rails new`で自動的に実行済みになっている？`.git`ディレクトリが存在していたので省略。
$ git add -A
# $ git commit -m "Add hello"
$ git commit -m "Initialize project"
```
この時点で[GitHub上に新しいリポジトリを作成](https://github.com/login?return_to=https%3A%2F%2Fgithub.com%2Fnew)します。

```bash
# リモートリポジトリの設定（ユーザー名は自身のものに置換）
$ git remote add origin https://github.com/<あなたのGitHubアカウント名>/toy_app.git
$ git branch -M main
$ git push -u origin main
```

---

## [2. Userモデルを実装](https://railstutorial.jp/chapters/toy_app?version=7.0#sec-demo_users_resource)

`scaffold`（スキャフォールド：足場）機能を使って、Userリソースの雛形を一気に生成します。

**Directory: `toy_app/`**
```bash
# Userモデル（名前とメールアドレスを持つ）を作成。
$ rails generate scaffold User name:string email:string
# データベースに構造を反映（migration：移行）。
$ rails db:migrate
```

### ユーザー機能のルーティングとアクション
`scaffold`によって生成された主要なエンドポイントです。

| URL | アクション | 用途 |
| :--- | :--- | :--- |
| `/users` | `index` | すべてのユーザーを一覧するページ |
| `/users/1` | `show` | `id=1` のユーザーを表示するページ |
| `/users/new` | `new` | 新規ユーザーを作成するページ |
| `/users/1/edit` | `edit` | `id=1` のユーザーを編集するページ |

<details><summary>動作確認：ユーザーCRUD機能（2~3個のデータを作成しておく）</summary>

#### ユーザー一覧
ユーザーの一覧を表示するindexアクションのURL（/users）を見てみます。
ページに移動するには、ブラウザのアドレスバーをクリックし、ルートURLの末尾に「/users」を追加します。
現時点で登録済みのユーザーはいません。

#### 新規ユーザー作成
［New user］をクリックして`new`ページを表示し、適当な名前とメールアドレスを入力し、
［Create User］ボタンを押します。
`show`ページが表示されます。URLが/users/1と表示されていることに注目してください。

#### ユーザー情報の編集
［Edit this user］をクリックして/users/1/editにある`edit`ページを表示してみましょう。
ページ上でユーザーに関する情報を変更し、［Update User］ボタンを押せば、Toyアプリケーション内のユーザー情報が変更されます。

#### 新規ユーザーを追加し一覧画面に増えることを確認
上記の手順を繰り返し、ユーザーを２〜３名に増やします。
'index'ページを表示してみると、増やしたユーザーが表示されていることを確認できます。

#### ユーザーの削除
[Destroy this user]をクリックするとユーザーが削除され、indexページのユーザー数が減ります。
もしこのとおりにならない場合は、ブラウザのJavaScriptが有効になっているかどうかを確認してください。Railsでは、ユーザーを削除するリクエストを発行するときにJavaScriptを使っています。

</details>

### 各ファイルの役割確認

**Routes: `config/routes.rb`**
```ruby
Rails.application.routes.draw do
  resources :users
  # root 'hello#index'
  # root（ルート）ページをユーザー一覧に設定（仮）
  root 'users#index'
end
```

**Controller: `app/controllers/users_controller.rb`**  
`index` アクションにUserモデルからすべてのユーザーの一覧を取り出し、@usersという変数に格納する処理が書かれている。その他、最初から各アクションに対応する処理が書かれている。

```ruby
class UsersController < ApplicationController
  before_action :set_user, only: %i[ show edit update destroy ]

  # GET /users or /users.json
  def index
    @users = User.all
  end

  # GET /users/1 or /users/1.json
  def show
  end

  # GET /users/new
  def new
    @user = User.new
  end

  # GET /users/1/edit
  def edit
  end

  # POST /users or /users.json
  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        format.html { redirect_to @user, notice: "User was successfully created." }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /users/1 or /users/1.json
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to @user, notice: "User was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /users/1 or /users/1.json
  def destroy
    @user.destroy!

    respond_to do |format|
      format.html { redirect_to users_path, notice: "User was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_user
      @user = User.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def user_params
      params.expect(user: [ :name, :email ])
    end
end
```
**Model: `app/models/user.rb`**
この段階では継承関係のみが記されたシンプルな状態です。


**View: `app/views/users/index.html.erb`**
Railsのコントローラ内で宣言したインスタンス変数はビューでも使えるようになります。
この場合、`index.html.erb`ビューは`@users`の一覧を並べ、1行ごとにHTMLの行として出力します。
今はこのコードの意味がわからなくても問題ありません。これはあくまで説明のためのものです。
```erb
<p style="color: green"><%= notice %></p>

<% content_for :title, "Users" %>

<h1>Users</h1>

<div id="users">
  <% @users.each do |user| %>
    <%= render user %>
    <p>
      <%= link_to "Show this user", user %>
    </p>
  <% end %>
</div>

<%= link_to "New user", new_user_path %>

```

<details><summary>scaffoldで作成したUsersリソースの欠点</summary>

* データの検証が行われていない。
  ユーザー名が空欄、でたらめなメールアドレスでも登録可能。
* ユーザー認証が行われていない。
 ログイン機能が無いので、誰でも無制限に操作可能。
* テストが十分に書かれていない。
 Scaffold（土台）と言える部分のみのテストコードしか存在しない。
* レイアウトやスタイルが整っていない。
 生成するのはあくまで骨組みのみ。デザイン性が皆無。
* 理解が困難。
 Scaffoldは素早く開発するための機能で、学習用では無い。


</details>

---

## [3. Micropostモデルを実装](https://railstutorial.jp/chapters/toy_app?version=7.0#sec-a_micropost_microtour)

`scaffold`（スキャフォールド：足場）機能を使って、Micropostリソースの雛形を一気に生成します。

**Directory: `toy_app/`**
```bash
$ rails generate scaffold Micropost content:text user_id:integer
```
`scaffold`ジェネレータによってRailsの`routes`ファイルが更新されます。

**Routes: `config/routes.rb`**
```ruby
Rails.application.routes.draw do
  resources :microposts # Micropostリソースのルーティングが自動で追加。
  resources :users
  root 'users#index'
end
```

Micropostリソースのルーティングは以下のようになります。
| HTTPリクエストメソッド|	URL|	アクション|	用途 |
| :--- | :--- | :--- | :--- |
| GET|/microposts|index|すべてのマイクロポストを表示するページ|
| GET|/microposts/1|show|id=1のマイクロポストを表示するページ|
| GET|/microposts/new|new|マイクロポストを新規作成するページ|
| POST|/microposts|	create|マイクロポストを新規作成するアクション|
| GET|/microposts/1/edit|edit|id=1のマイクロポストを編集するページ|
| PATCH|/microposts/1|update|id=1のマイクロポストを更新するアクション|
|DELETE|/microposts/1|destroy|id1のマイクロポストを削除する|

**Directory: `toy_app/`**
```bash
# データベースに構造を反映（migration：移行）。
$ rails db:migrate
==  CreateMicroposts: migrating ===============================================
-- create_table(:microposts)
   -> 0.0023s
==  CreateMicroposts: migrated (0.0026s) ======================================
```

<details><summary>動作確認：MicropostリソースのCRUD機能（1~2個のデータを作成しておく）</summary>

#### Micropost一覧

#### 新規Micropost作成

#### Micropost情報の編集

#### 新規Micropostを追加し一覧画面に増えることを確認

#### Micropostの削除
最終的に少なくとも1つは`user_id`が`1`になるようにしておく。

</details>

### バリデーションの設定
`vallidation`（バリデーション：検証）機能を使って、投稿内容の長さを制限するルールを追加します。

**Model: `app/models/micropost.rb`**
```ruby
class Micropost < ApplicationRecord
  # content（コンテンツ：内容）の長さが最大140文字であることを検証します。
  validates :content, length: { maximum: 140 }
end
```

<details><summary>動作確認：MicropostのVallidation機能（投稿内容の長さを制限されているか）</summary>

#### 新規Micropost作成

#### Micropost情報の編集

</details>

---

## [4. UserとMicropostのデータモデル同士を関連付け](https://railstutorial.jp/chapters/toy_app?version=7.0#sec-demo_user_has_many_microposts)

1人のユーザーに複数のマイクロポストがある。  
**Model: `app/models/user.rb`**
```ruby
class User < ApplicationRecord
  has_many :microposts
end
```

1つのマイクロポストは1人のユーザーにのみ属する。  
**Model: `app/models/micropost.rb`**
```ruby
class Micropost < ApplicationRecord
  belongs_to :user
  validates :content, length: { maximum: 140 }
end
```

<details><summary>動作確認：Railsコンソールでアプリケーションの状態を調べてみる</summary>

#### Railsコンソールでアプリケーションの状態を調べてみる
```bash
# console（コンソール）
# Railsアプリケーションを対話形式で操作する。
# --sandbox オプションをつけると、終了時にDBへの変更がロールバックされるので実験に便利です。
$ rails console --sandbox
>> first_user = User.first
User Load (0.1ms)  SELECT "users".* FROM "users" ORDER BY "users"."id"
ASC LIMIT ?  [["LIMIT", 1]]
 =>

>> first_user
 =>
#<User:0x00007ffbf1331658
 id: 1,
 name: "Michael Hartl",
 email: "michael@example.org ",
 created_at: Thu, 10 Mar 2022 00:23:31.441663000 UTC +00:00,
 updated_at: Thu, 10 Mar 2022 00:25:04.172206000 UTC +00:00>

#<User:0x00007ffbf1331658

>> first_user.microposts
  Micropost Load (0.2ms)  SELECT "microposts".* FROM "microposts"
  WHERE "microposts"."user_id" = ?  [["user_id", 1]]
 =>
[#<Micropost:0x00007ffbf16807a0
  id: 1,
  content: "First micropost!",
  user_id: 1,
  created_at: Thu, 10 Mar 2022 00:46:02.263125000 UTC +00:00,
  updated_at: Thu, 10 Mar 2022 00:46:02.263125000 UTC +00:00>,
 #<Micropost:0x00007ffbf1653a70
  id: 2,
  content: "Second micropost",
  user_id: 1,
  created_at: Thu, 10 Mar 2022 00:46:14.079131000 UTC +00:00,
  updated_at: Thu, 10 Mar 2022 00:46:14.079131000 UTC +00:00>]

>> micropost = first_user.microposts.first
 =>
#<Micropost:0x00007ffbf16807a0
...
>> micropost
 =>
#<Micropost:0x00007ffbf16807a0
 id: 1,
 content: "First micropost!",
 user_id: 1,
 created_at: Thu, 10 Mar 2022 00:46:02.263125000 UTC +00:00,
 updated_at: Thu, 10 Mar 2022 00:46:02.263125000 UTC +00:00>

>> micropost.user
 =>
#<User:0x00007ffbf1331658
 id: 1,post:0
 name: "Michael Hartl",
 email: "michael@example.org ",
 created_at: Thu, 10 Mar 2022 00:23:31.441663000 UTC +00:00,
 updated_at: Thu, 10 Mar 2022 00:25:04.172206000 UTC +00:00>

>> exit
```
</details>

## 2章 完了（サーバーの停止とGit管理）
**Directory: `toy_app/`**
```bash
$ Ctr + C       # server（サーバー）を停止します。
$ git status    #追加の前に状態を確認。
$ git add -A    #すべての変更を追加。
$ git commit -m "Finish toy app"
$ git push
```
