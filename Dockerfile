# check=skip=UndefinedVar ←build後のWarning表示を抑える措置。「UndefinedVar: Usage of undefined variable '$HOME'」
FROM ubuntu:26.04
ARG TIDB_VERSION=v8.5.7
ARG TIUP_VERSION=v1.17.0

RUN apt-get update && apt-get install -y curl

# デフォルトユーザを登録。-mでホームディレクトリを作成する。パスワードは設定しない。
RUN useradd -m -s /bin/bash user1
USER user1
WORKDIR /app

# 次のcurlで失敗した時に、buildを停止させる。
SHELL ["/bin/bash", "-o", "pipefail", "-c"]
RUN curl -f --proto '=https' --tlsv1.2 -sSf https://tiup-mirrors.pingcap.com/install.sh | sh
ENV PATH="/home/user1/.tiup/bin:$PATH"
RUN tiup --version

# tiup起動時に自動的に最新のコンポーネントをインストールするので、ビルド時にあらかじめインストールしておく。
# prometheusにnightlyもあるのは、コンテナ起動時に以下のエラーメッセージが出力されたため。
# Error: Playground bootstrapping failed: component(nightly) not installed, please try `tiup install prometheus:nightly` to install it
RUN tiup install pd:${TIDB_VERSION} tidb:${TIDB_VERSION} tikv:${TIDB_VERSION} prometheus:${TIDB_VERSION} prometheus:nightly playground:${TIUP_VERSION}

CMD [ "tiup", "playground" ]
