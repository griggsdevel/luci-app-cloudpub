module("luci.controller.cloudpub", package.seeall)

local function shq(s)
	return "'" .. tostring(s or ""):gsub("'", "'\\''") .. "'"
end

local function exec(cmd)
	local f = io.popen(cmd .. " 2>&1")
	local out = f and f:read("*a") or ""
	if f then f:close() end
	return out
end

local function status()
	local t = {}
	for k, v in exec("cloudpub status 2>/dev/null"):gmatch("([%w_]+)=([^\n]*)") do
		t[k] = v
	end
	t.publications = exec("cloudpub ls 2>/dev/null")
	return t
end

local function is_target(v)
	return type(v) == "string" and #v > 0 and #v < 254 and v:match("^[%w%.%-_:]+$") ~= nil
end

function index()
	if not nixio.fs.access("/etc/config/cloudpub") then
		return
	end

	local page = entry({"admin", "services", "cloudpub"},
		template("cloudpub/main"), _("OpenCloudPub"), 63)
	page.dependent = false

	local ep = entry({"admin", "services", "cloudpub", "action"}, call("action"))
	ep.dependent = false
	ep.leaf = true
end

function action()
	local http = require "luci.http"
	local a = http.formvalue("action") or ""
	local out = { ok = false, message = "неизвестное действие" }

	local function done(ok, message)
		out.ok = ok
		out.message = message
	end

	local function run_ok(r)
		local okm = r:match("ok=([^\n]+)")
		local errm = r:match("error=([^\n]+)")
		done(okm ~= nil, okm or errm or r)
	end

	if a == "status" then
		local st = status()
		for k, v in pairs(st) do out[k] = v end
		out.ok = true

	elseif a == "install" then
		run_ok(exec("cloudpub install-clo"))

	elseif a == "set-token" then
		local token = http.formvalue("token") or ""
		if token == "" then
			done(false, "Пустой токен")
		else
			run_ok(exec("cloudpub set-token " .. shq(token)))
		end

	elseif a == "check-token" then
		run_ok(exec("cloudpub check-token"))

	elseif a == "save" then
		local he = http.formvalue("http_enabled") or "0"
		local ht = http.formvalue("http_target") or ""
		local te = http.formvalue("tcp_enabled") or "0"
		local tt = http.formvalue("tcp_target") or ""
		if ht ~= "" and not is_target(ht) then
			done(false, "Некорректный HTTP-адрес (host:port)")
		elseif tt ~= "" and not is_target(tt) then
			done(false, "Некорректный TCP-адрес (host:port)")
		else
			run_ok(exec("cloudpub save " .. shq(he) .. " " .. shq(ht) .. " " .. shq(te) .. " " .. shq(tt)))
		end

	elseif a == "apply" then
		run_ok(exec("cloudpub apply"))

	elseif a == "ls" then
		out.publications = exec("cloudpub ls")
		out.ok = true

	elseif a == "unpublish" then
		local guid = http.formvalue("guid") or ""
		if guid == "" then
			done(false, "Не указан ID публикации")
		else
			run_ok(exec("cloudpub unpublish " .. shq(guid)))
		end

	elseif a == "add" then
		local proto = http.formvalue("proto") or ""
		local target = http.formvalue("target") or ""
		if target == "" or not is_target(target) then
			done(false, "Некорректный локальный адрес (host:port)")
		else
			run_ok(exec("cloudpub add " .. shq(proto) .. " " .. shq(target)))
		end

	elseif a == "self-update" then
		local r = exec("cloudpub self-update")
		local okm = r:match("ok=([^\n]+)")
		out.reload_app = true
		done(okm ~= nil, okm or r:match("error=([^\n]+)") or r)

	elseif a == "update-clo" then
		run_ok(exec("cloudpub update-clo"))

	elseif a == "uninstall" then
		local confirm = http.formvalue("confirm") or ""
		if confirm ~= "1" then
			done(false, "Подтвердите удаление")
		else
			local r = exec("cloudpub uninstall")
			local okm = r:match("ok=([^\n]+)")
			out.remove_app = true
			done(okm ~= nil, okm or r:match("error=([^\n]+)") or r)
		end
	end

	http.prepare_content("application/json")
	http.write_json(out)
end
