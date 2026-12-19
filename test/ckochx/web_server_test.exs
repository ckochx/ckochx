defmodule Ckochx.WebServerTest do
  use ExUnit.Case, async: true
  import Plug.Conn, only: [get_resp_header: 2]
  import Plug.Test, only: [conn: 2]

  alias Ckochx.WebServer

  test "GET / serves the website as HTML" do
    response = WebServer.call(conn(:get, "/"), WebServer.init([]))

    assert response.status == 200
    assert get_resp_header(response, "content-type") == ["text/html; charset=utf-8"]
    assert get_resp_header(response, "content-disposition") == []
    assert response.resp_body =~ "<!DOCTYPE html>"
    assert response.resp_body =~ "Christian Koch's Website"
  end

  test "HEAD / serves the homepage headers" do
    response = WebServer.call(conn(:head, "/"), WebServer.init([]))

    assert response.status == 200
    assert get_resp_header(response, "content-type") == ["text/html; charset=utf-8"]
    assert get_resp_header(response, "content-disposition") == []
  end
end
