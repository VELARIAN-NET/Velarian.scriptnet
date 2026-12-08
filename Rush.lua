-- Lua and uhh this is made for rush hehe
local Env = (type(getgenv) == "function" and getgenv()) or _G
if type(Env.VelarianUnload) == "function" then
    pcall(Env.VelarianUnload)
end

local function envFn(name)
    local f = Env[name]
    if type(f) == "function" then
        return f
    end
    return nil
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    task.wait()
    LocalPlayer = Players.LocalPlayer
end

local CONFIG = {
    Title = "VELARIAN",
    Game = "Rush",
    Version = "v1.0.0",
    ConfigFolder = "Velarian",
    LogoFile = "Velarian/logo_v1.png",
    MenuKey = Enum.KeyCode.RightShift,
}

local LOGO_B64_PARTS = {
    "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAABIFBMVEX97d775tj64dDz4Nj12cjzz7v1xafpxLPrt5nwn2vPm4b4hDr4dSnIf1",
    "v7aB7QaDLgTh2sfnGlbVabWz6ZSCN3Qy7aMBO7Jg6RMxKVHAh1NBloMh1uJA1ZMSFYKRhTIxNTHQxIGww/IBQ9Gw88GQ0/Fwo5FwswFw04FAkv",
    "FAoqFAwoFA0mFA1wDgM3DwYuEQguDQYpEQgmEQknDQYjEQogEAohDwgiDgcfDgchCwUeDggcDggdDQcbDQcaDQccDAYaDAYZDAccCwUaCwUYCw",
    "UaCAMWCwYWCgUUCQUVCAMSCAQQBwQSBQIPBQMNBQMLBQMLBAIIBAILAwEIAwEHAwEGAgEGAQEFAgEEAQADAgADAQEDAQACAQECAQABAQABAAA0",
    "nzU/AAAiwElEQVR42nVbCVsay7ZtCUPTpgP0IMhMMzSgEUEmEUUQ56gxw0lycpP8/3/x1trVjebe7+04HYXeq9aeq+pof/78/v2H8us/v5T84S",
    "flN/6p3/wM5N+fP7/j2/fv8uOPn79+4Ycf6i0vwgfhob/D5/wJv//5JU8Nv/yiBi0E8Pv375dHqNfKc3+KFpHv3799JwD5/jME8PPlbT9fQfit",
    "tP7+E8pvPhG/3yBRS9TCP0P/7xDqqxX9UZq//5QPkW/yofgIAf769S++/vj3l4L0b7iM36L2N9e4WZUoCyn5pW1QhqB/BSv+Hi77RTUVh99+bu",
    "Qvll79+ucri76sTeEQGPJn7cUH1J/lUS+6Nj99+yaf317+8Lcmscm/P3/8+CY//XgNcGNY8SmuU1HBX2kvNvqzWX+gL9BPtV8h/0AI4JtCFXwL",
    "OKBP/pC/fnv13u/4nbKUoil012Ctf/4C8Ip8yD/U+PV/BL/fAPj27euXr9/VivmmH0r5K/mqGFM0/XyFQNb+W4LlbwCBsUXzZyWbH+Q/5C//fF",
    "PEfIHgxx+0xvdviriv3/4LMlH9+PmXzYhElhsyELikcM9F/KOUfhL5HP4Y4iEPQsCX56V/8uXrq2XLD1+/EtgXsPP1cwjh28amr/1CtGov9BPA",
    "N5r6lfq/ZAPgH1H0/FSyS0/PXxTbkC/Bl4CuL1/5GWIANYLktWuGYfhHpRAa8qsi/9P/JwGCrwqA53pPX6iTC/78/PzMT/ny+fPzi93Ix8Yi38",
    "UkL8EhAH5uUt3rxT98eCUPGxLCpX798nx/8ggCyDmUPj3ef7x/gnyEEMjzx4+f8PFJQG1YUQZRRNAI2u9fL87/7WX1f2n/C8On8FFia7X+56en",
    "+7ubpXd1c3fz+PgoGEQeH/EFmJ4F1edPoQ/RX8EDyNeYF36qXPftn0C/Unh7eXt7GchtgOHx8dMnLOqjMEsIEgrPT/c3V8tRyfJOllc393jV48",
    "enR6p/4M9A9BSg+qSgK5f9lyQQwL8/wuBT+rH6UPXx8QaCwvDwwGdyNc+flbt/+fz54+P9/cnMszPu3snJ3d3dfaD34WHzngf1KzHOF+VFyg7a",
    "fyAq97zWT9VHh5Cjo6Pj4wDG7e0GxSM5+KIIeMZK/VKp5LsZl9/37u8CnVzIHT4g/LLB/jnID4qB//yrEsA/L/qh/vDgRQDj+IUK4QIInj+Lc3",
    "/5/BH29zMZy+WnlbGHN+DgwwdRe6uoXK/XhH8n0D+KARUFv35qKKQ/mQGh/9NG/9HBwfvd3d3i+/fVWlNhOFRUHK9WfNQH4UC8gO5/NSxZGSVW",
    "6Wx5I8pvrm8vLy5Wq9Xx8UTeuBYIJEGiSWoFAYTJ//Nr/bvpd5B0eieb3X1ffQFBGIBwx5WIET4DwN3VaM9zM0YC6v392dUNV37r+xerBTQf9X",
    "udTq8/mBxvIDCWVDD80KQAfEOhEwN8eNGfFgjEsLMDEIqJg4Ne72iyuggRQOACd8uR79qZjJ7JuKX90fKasu76x5PJ0VG/0240m/VGq4M3kr47",
    "kvAJ9Eml11QCZgS8Xj+U7qR3AIHqCSWdLVarNUiz1e4dYSn3yp0kA92c7buBAQBhdrqG+jVWP+Hi281a1bULlVqj0wcJF2K/x08qHAHge5iAPo",
    "f+J/p3dwVAOrubze4oMtK5YtF1y5VavTNZbShAnnm8u/Esyy0hDEtuxt6D9svVakH17VazVqnYiVgmX6jU/f4R7SceFHqiJnV944C39P9dGp4A",
    "iGN3lwAUDSkjGrOLhbLXnV7cIt98YnoDgPubke95vp2x+W20Xq2mk+NJvyfaK4U83pbQM0AA8gIEDxIMQKBJ/RT9jyQA+t+LfrHCrgAQN9hJmd",
    "vRrS0tYSSMcmMwX3Mdkt2Q5e7vrpcz5oG92fn19cUEtu93WvVq3s7n87mcEYUknPJrBOIHMIMWVj9JW9B/KPoRhDvZnWxAAJafTkYikSg+NE3b",
    "sir+eHUNKwgE5Nl7pOKzmef687P1+mIlq6/XqlYskrBtwzSjsWhUdwrlwA8UB49iB+0r/VhWz6RxdFiF2iyTQDYr3wBgJ61HY1uQyFYkuqXhn9",
    "3egxEkpJ4A4OkBpQiON0TCgf7poHPYqJXdfEaLbukJLRaPx2NRw7Tccq0FBBILKp9+/KzRjZC1P0jGggGwbmqGbuFBfFB/s6VRtjQhYStiN7oT",
    "iShS+SQUEMINo281H/RqbsHVY4ZjbIF7UBfX4wmQYOQr9RaNsLrcZDPt86ePon41YM44hOlpgffUrQhIm8loRFMCBvBALWLX/OF0RQAfHlTVeX",
    "hg4r2+nY9X037JiOpGZMvIWYloLBaLRPWkHo/FonoeRmjTCAgSLABv/qR9Fv23q369hzRHA+wGAORL1khwzQEDETyOEGIFfzBdhdXpHnUGuf+W",
    "ENbz1aDnwuaxRMwAiCgWH9eVEaIJq1Bpwg+Zn46OiODxowb3Y/BN2m4bufZ9drf6Pvu+qQDs5rJmAtxFtkS0LUQTJB7TrMMBqhM6hg/XUnLCyn",
    "N7ezHpNl2DemORmB4DgriejGtRIooayEdA0EeCyJQuV6QAJgAArN813Gr7AP4HvQBA/XbGMKBfAaAjx3Qlcd3tDWDIiw+l0odrMh8KXGDQs6kN",
    "lBuWYyeTwBDV43iArpsMhGazjXzedivHQgFM8BAAcJBqQT+pF/056NcT0UTsDdwoklC6DcvKGHHzwGc0XV76HrV/uLy4vGXJvUQOGhzC+Y3Emz",
    "dRJ1+wzZSuRbRYyoQ3JBI28mGNENpS4+kF2sePkv+Omm6t+QIAgtIOAmKxRPRNgtQnk6ZlmrZtW4bpHihfXl1+WN9eT0v+aiWFl6UXLmDZhUwE",
    "Pp/P26mUrWtazHYcPZqImo5bkJLSbAYp6YMCsF5NOpX2QbMmDggD5GzWdxAAoXYjmUw6eFvFNk3DAo9AoDgAAxO7Tt3z6XgyGPT7nc5Bvcy1u4",
    "WCk3LyDqDnnZQRQRjETMfJ5VnXmgek4PJWU0FwuTrqoAmqZRWAnJQ2AybQDR3foN90DtrtZrNqm04RDzjg+1Uc3F6gfzueDPb6cC6U/najXnPc",
    "spPKA4BTyAuIlG3Tm6LxFLLqu7SDRzTFCNpTAIAt4EFVABzA/ZT+QMyck0Z6yuVyjuOkUinLgiXcUutYAQB/g24P/JVLlEKh4Nqu6+IlDl9om/",
    "xwjFiMucBEcXDebb8FBCBYXRIAAgj5++hIAMD6BSskICjyeFbKNM3t7e0kMko8qkXiRsYuBACuV5PuYY0NEaKfaYICH0T+YBakqBQaQ2gCQBGS",
    "3t5OE8HxShP9IEAB2KEL2kqvUi9LsSiAAP0U08kV8Wb6AALvcnLUtHV4Cnw2or15g5iF+leCDJYw9AijGOlZAOTeEkHt4OhYe7infkWAAmAHC1",
    "f6baXeFP1Kfa5YlaLCRnl9eTE9KmfAB527bBtQTmEKVhJBUKYcx9S3SEHcpAsKBds5UqBJHaD+XrvdLgJALmQ+AwO6avEZU8RAClL62+KCIADF",
    "b+W7pYPDng+pN6qG9uYvCFuRZApeCCPCpEjJeq4cAkiRAu3+jgZAAUfv1gSA3aIVIii8RyW0pNGDcsYE8ls8VSzWGMSMAVQ/ABgcHfldxF+v49",
    "c9NxoAeEP10Ugc+s0CchKSAvwwauSEgdQGgPKAox5aR/wBAKqWeJ9d8o4XB8WddykziAiVFCJmSMDqQppPIBgP0QNNBv1up+WVEy8UICUnqQmx",
    "k8+n4EBMKTABfGB7A+Dm5na1mvTatWresU00obWK+H/pwyXHiQM0ZClTRaMkpa14ThhgTV2vr9mCrBaL2XQ6BYTuXwCisXjSyQMBTIBMAB9KxE",
    "w7XykqApIhA9cgoNOs5PRILKKb6FuYexDmXRUau+jIjIAB2lWziqip/QnnDMr1+vziYrGQPNipe4XYCwPUn0feQJWpVstFdKcxq1oGAUiOiOhc",
    "VQFAHum1KkUT0RqVtGuDAHie7dE7D4lgx1QWIKlbcKNas8dBZ0r9e/tAsL5YDMeDru9V7DcbH4jrTr6MZAijl/P5SrVSddEQiAGQ2eMSBXBCpu",
    "Fes+LoLPloGgzDddG/WXQClBsgyAFBSjwgEUVy2bKL0lYcT6cXFxfr2Wx5fn6+no+Ge7TASxTE40jGlYJToHVRxiqca6qhA8RjDkzJMGQpbNfy",
    "OjIGWg6UbSAol7xyHX4155iOPvEdGlND+SD6YlKAPHB0PF/M56PRKeT8/GQkBLjREABDvlCu5J0qHCDnojqI/moxJw4QMUHAQQCg36rZaJqi7H",
    "pjdIC2jzwzma5YcVEkatKZm3BBxDV6Yw5a6Gsmk/F87pVOTk7xDwQgCMuZUH+CBiigFEF7sViuQDWGqlD/djRJXz5kJrxdE4CbjLNUwAngbiUM",
    "UZPpgkX+kkY4qKaJIJVgZKE31nOFWhMD71Hf80vuvufPZrPhPggobwiAATBDFYoSgZZNLqrVzfq3ga4oBKwEALy3aiLJJdj2AIDb6gwwAqPFWV",
    "8KBQe7mJKBAPMB7ITJJF+ptdqdfr+ERO26/ng0GvxFQDRBAxSQgA07b2wx+oiARYAi+oWAS+3hDlEACghAD8pvqdOFAS7m44tVAKCZFQSYj1hb",
    "SAE6/E6n2yllDNcfQrq+ELD12gBFA3QlTFZFzEUsQo7Sb0g674EAArhdTY86bftFv40BCq3zYjqWJmvCOlUU/el3nNCAgBRg4u8EDAz291AIKp",
    "sQQM5PmnahaGpwWnHvBKtgLgXt77bjUk5US3SrPUpDdtSpuEmFwC7DA/uDgXJCjLlHhz1QkBMK3gEBhwQsCAjaftkruX7JG3ZZBsrum63QAHrK",
    "tPKFlM5JgiMBWzHnHfUndbtI/aop/CD9wCWM0G4XMEcaluv1O92+yEASfMn12mh3qukXBEIBhpyW3+97pcFgwPV7LwQkEnEbuddFI5ZgAYyjEz",
    "C4eiwfvZ20hFLP2JQSwDUW2u/0DnulUutIdHd8v93xO+gxD23dQqFu1nLvgl2bZISBQApavt/163vkvwUC7NAASPnwQHRkGc4SbKJikS19GwC2",
    "k8Hyg57ygwIgRjhCQUVTPZgM+32/0Sy4LrNNv9dw3UaL+yzZd0reCgITFOAFfrff7XZJQLmga4H+hO6UmYNtzLExzmZs1OLbUG/limXRL1t/HJ",
    "LREaEaXExJ92Q6GU/nU9aUssXmpdzodDp+r4N+HACK714h0OLiBa1Wh+r9BgxgbfTHTWSegu3YWLgW46CIDKpvb9u5otAP/kW/DCa0ALoqmvxo",
    "Mp0vFtNJt1U243HMQG4L0qjDvJJFnbchhOSWoqDRaCAUfUWAqsPQn0CWQw62C04ynjBMpm/0AkkbcVBB48b1H4l+AXB/B/2DTgftTA/ZDwAGfs",
    "1Kmm652qzXG55Xq1TAJ5Np8d12QMHbJFamKICr0AEqyEFRCQAQkMrni3kMQ5Q8qlwEbRnnEVGP5feC3UZuEbAfWAw6B2UMzq3+hAwMOm7Swpq9",
    "OtdewHwj0VEuF53t7YCEt5i3QEGVRoAgBagcFMUEl6S3vWUbUEYfhkECIcCyUK6G+vtHasOV2wva3c162q+wDXMbncEUjUW/YZoVAKhjwkGbGz",
    "M43SHuinnm8QDBdlx5QR1WaAQhCO2iWyT1FvNPXrGAibDMJ9KXOJ2rqe5W9v+1u+vVuFvRMf1magAwBwMVswDdWH6t7CY42yKVbpmYcnKkQCF4",
    "CwRCAWiqw0outL/lr5PJVA7DDyh3Utvoo3UMRSxFssfZgjO3CGC62SZiRzTttgoYQ9x6fwgGxpOS3ajD97ya66KQIJOjTMaTCcy7ryh4tx0VL4",
    "DASdD54TdJg3MDZsc8G3GDg1AU5dtwCKDZardbrXbF66m59lZ22R7REV0vxt1WE8WBFgCA45LbabQaHum3HCPKcSIqeyxm7sULEIxbRp7MoulJ",
    "McVJz6ujbS9gMLWDPpZNTgylMNDfaBUK7XCjjJvGAAAnmCP0OyxA9MHxpFLugICayy7eikWiyGMRjIOxmG6Bgk0svtWj6PmweFg8qSeiav8GIV",
    "h0SL2OMRQ+aKGEIy8FAPBUt0ZfW61li+3jRwAAggWb6imzwHw8HNYrHfqVFU3E9ATaRNPSkUuSRixi5HIbL6Aj6jT09tuUJeGvKwLQ86KFRRGy",
    "C2UEcN7WkZgqDQJo1iqWXUW7IwAeHp4IQHb41rK/sVgtxmiuW+UG/cqOSR9MBm0EFxKb7TIQNgDebeuE48BTomofQ48nc2hALUznlqlb9PwKol",
    "dP5gkALatro0NxK/5gQQCPTx+fCeBe7XOu2d2PvVK9Bd9CYNtGIo4++I1hui6a2jwqNXd+374gYLgxwi3qR8WDo9i5VCpfrVYgTqHZaHDRVTuZ",
    "r5EA1G4roSOltAartdozDwHc3RDC7Xw0dTOeX8hXyrbaGIrFDCgvoLpb8ajB0Tr0Q4n2pFOAgICopEBMIinboXoVde0O1DZqeRN9PHMtOMhY1T",
    "p84OL27p4bpQTwoDi4ud4vDWdgAL0VHqtHxagZbg84ZcdmWUc+lNEe5G+rrJxE3S3ZqpslAKS/HCYQboW1oZLSaTfL5SYLK4p8vWa77HjFBR4f",
    "Pz4HDBDB9QfP2lvM5vNBt1sA4fLMSKZcKucBoMCWLRExkOVBQXKTEHWbBERDAlJuLl9l/8uuuSetBRCABv7XUb/rd9wS+vnF+oYEPL0CACNcn4",
    "6hfjYeD0CBlUBuxBSQsBHqZceBS0aZilhlkO2Z8yQfggKL+mOBBTCHVIuulcodMOWi6ggCdI+dHqotWo6yh2lifX13L2epz59fA7haL+fT2RQT",
    "hl92rIyNHAQPtAr1esGu2HGDiSlvm0y5VL39TjaNbH0rJABtkoOiaSe309kaay4B9DosV22OEZPJcFL354uLa563CAEEcKfk5nq5PEeDT/2eh5",
    "HORQwmMC0jkTZQVUwXIW2ZDLy30E87UH9S545UQgCYRSdfq6bkgKVIADw28luNsltvoNNF0zOeDoar9TUMcP/49MRjXG2j/mp5xgGLA069Xilh",
    "PDYShkUnz7vKE5FyYfu3b9Np6kfuTVJib3gcgIYaaQkGqDk7WTnoOzjglngfSbViZ1yPDSwbnvlifX0rp8sC4JkAbiDQfzKDeq6+4qI6W7aNVq",
    "DieYCDquigv5C+9m06J3tc3LATANE3UdT+FGZHGwRUc9lsdncnnVU26CPwSmXLcCulSp3jHsZpWb8cdAiAq0D9mVo9m9tMIpEpeGiyyhVpxmqy",
    "/yXMI/Gobb6k7BiCgzi6sFRWjlizuZ1sWs6ZeOK2y7PWTstWB8puxiqh2HJT5TY4Xg8AeFfXN1dXZyeYLuse9JcyGGPsGhaOeoh0WBb1TkpSD0",
    "qgAFA7DCjSuh6JvEkQgCjGCJt9/16OmXayVQBot1wUetllsr3ueH5xfc2jbUWAIACAK+rH8j3bBf3W1puEW/bq4rplmL6AZJ4OMm8qlUxViUB2",
    "nNCnxOEBBECjc49TDvyy2Z23CIT8wUGv3UBPlzH0jFUo+90x7H8TAAj0P2sn0L88GXVLpVLGrpQKxpuYDXtBfafVRAa07VQ6yPywNLe8ipzyxP",
    "sjW/h4oxhQh41yypTNYQ4r5vI8l2hUUFMMHTm01BAGbsQDBIBcNNHoAGezoQ87cUfQ1qNWqeyhdWi05dQ3FbahnC7zKL+pXK6Yz6f0eESd5EQi",
    "ZEAQ5AII6sCheXjYa7fdYNPXsDwycPNigWcF4E4A7Psl2R50XUN3SzSA7M1Xi6mw7nF/kVLOyZ6Do0cDAFtR3cxus+/Ovd+tVnO7ct5S5fYDAL",
    "R4emHhuZZVxsR/ff1CgNzmYB5QADxXAJQsZH84IPpHjCK5oPJup6i+pnaZ5BQilwz1b8V0EzVI9KYRhoqGYvOgjQHwoI3JgmEIp+6OV+IC0L9J",
    "QyGA0T5MYKnNcQMTAHpdGYW2N/qL6qClGbSgKPsYEJUkzHRKMb/r5KrFbCrFo79sES8HgE6n5dlWye8ONi4o91meeOFJAbi5Ws5GvjhhyXVLhs",
    "76Q7al9+BIHehXIyLmpLKbcpy4xs2aLS26vXHALB0kl4ynkBOyaTQmnMJ7nQ5KfBcNt9KvXOBRXODLF/rADQ+eR6M9z3I97jIYcXQg3E+S7SSM",
    "1Ns5GSnRN9MreYBRAAKTAPAZTykA+EhF9FQ6iyyVZjZOb9uyEYWpczgYz4V/uV2iANAGBHAzurqRPLi/V/I4ZXol20ia9CkBgKHaLIoDcqypVb",
    "hdaNhsvHkQoaFbjuvp4Jx9Gw1BOp1DkgAo/Ns287Xm4RHn7sWFrD+gQEH4qKKAuThIRft7MuqjFKmZSgBwU1fGalqhWrF5nmZYPAYTCrgBkNwh",
    "AdksNTvpNKZBLZklCW+TdvWAg+jqQgJQys6NcoSXYnRzc3bFUohaNBwMBhi3W3Uau1pUCJJxkwiCMOSdCPSWlpsyxQRynpouogbtZFM6AKAcpJ",
    "OGw6KUzTpm8VAm4fXtrQIg++vXbEhUIGoExGy4Xp6ezqfj4Xg4QAlFEMqupiN1L8pTImIAiAoRoEcy7RTdEHkoFgNFXDAAEEE6i2zlUH2RraHo",
    "v74GgFt2vhcz+NvoXCEIASAXAcH5+fnpfI7ZcCB3XwiBdcdJse6hDePAjSFfpkH0iUkzKQfqmB1Ton9nJxnT9FQKBXsXpaBYzL6XnSCO4vQ/6l",
    "/PplNYeW+4vAkBQPU1P5aj2fJifc6Nf7n+0pagrwoGOS+kcu4vNZscW8psDWMaM/GWns2J/h10iOjKUbEdxGCzma3KHTDuOF8TARr/6bgO81lu",
    "d3Z9r7xQu1qvWQ+vTvdHcv6wXgEBGzlM8hL3gkE5IeMAw0aD6Qj9WTIuACJmTpqgnSyGEuEsm3aK7cPD902lfiVnK7xdgbmHLqxnvNnVXQBgeX",
    "a+XELv8ny53iAYdFrS2R8oHmphGmpTWkJNGVNaXAiI0+/Yj2Rz20hQWH0qVwuufXGrd7WaThc8YFqvxl3Rn8h4o+XdgzLB6Ww2PzmF9ityoa5A",
    "AQDSIqapXu9AMDRD5SLQX3a5+2JGCMDMqX4IyQ/icDY76B0Gi79YoQ2cdgeL6RwApl12e4ZVgglCAIi9EXrFc3X+cy0z4nzYdxMGd5NR0Da3+l",
    "4BKGRcjL2Oo2skIJdXMZdFpFSb7VpNDveDy38Xw8V0Um9M5zxhWowHXqlUbviD0w2AvS7y9Gy+EDtAP13ldDbwXJd7KUdHgBCCCAHUm5bucvBG",
    "RYpochgsUYgmjLfdDnqHG/281rAYNGy3g3kYM/iCcb6/N5yvN2HIA8/OcDo/PVcECAmLKbLBgDlUrptwxHvFQL1mxa1igRzoWoyn+XLtaidVlM",
    "uPRyry5OqjPKxbt+zW3iJ0sOl0htEECTkEgO6ri6HsdCkIrhSCOU8Cp9PjY0Fw2OPBbrNOX+A2R8HgTIiJwdSMImon1o+aCAAYhSZifJ61XPJ6",
    "CS8WHXveVPTDzdbnF1zqZjLRuMvW8EEB/ICeiCZZ7iPJlYzF4ngykVt5PNlFJUAs4A21KkZVQeDEWLuL2Z2Umc1uy80OyfwUZVJ8nQ/9Pc4jct",
    "DK395sJoOnZ43bbHUAAAVIhUsC2FiC+yaEcCQnyxhw0DHUmAYqZSLgmZSVR2LGnGCzE3EEgKz/YrXeGwqE9XrojWbny9E+LzriFze3UhClL94A",
    "GAsDguBaspZKXESgMmOrVrXkOKlWZ6FAq27EM26+UOY+GeZG2OZ9yg4BiOwPVWCtT0ezs+V631c3LYOCHA4GAoA+sJifnv0N4CYgYTqZ9DvNQo",
    "an4Valhn4VHJTLeTOmWwqBU5CbOXnnsA8PmMpuE8zH7AOzL1HmzpbLsysBEHQEjwEB8IF6vdEZwwKLBV53Rje4DjEoAKSg03Z5ocUuVBqMgwbr",
    "UQHzOzyhXMHwVOduzIG6pTWZz8HnlJtuMMQScoYH49FLri4E8BQCQBRi/XjH6ZxHoPIy8cSAggtu4IOCRq0s+53oMnlRpiZ3JTFFJCyOkOijga",
    "vX66OhkOjFJN4FAvrVOabuk5PZCSH8NwPwgeFwzI2ROSsx5Xx5piAwIJmez1kf2SM0aCy18cOLshgf0RdwF8NwSxXM0I2Wz+u7gQxa3TloxZpO",
    "pAMYjWZcnfSF9/cvCLT5DMUAL6Ry+XF+KnSpMn1FGwgHgMB9FmbHvux68CDD4yyf0RO66XIvVG2F8FVwWn9Mw57MoX2Ibm9/OJqdnK+vguFwYw",
    "RtPj85QQSeQfN0LDKdnZwqBASBMrlYyU4qb0kxOattl4ZML626YLDNZJK74uWK1E3u0/nDMVIeBL3m3h4Mvbc/nJ0KBXc3L2EAACe0PAHM2BEO",
    "hgJhziItCFCoGdVzQghl0IP+AgY4ZHE2sfUWd6xt7lPIIUmx0hog6UP/dKT2XCBogxiOV7IhIRyEDEA/TDWfjQdiO8EAUwQkMH2CBJ7lhAJztE",
    "q8LOV1u3000jy0aakyLTuEncGEq4Dy2Rjs+3W5YVXxYYUTIFAOHjqiJgG4ODuZT4diZfGjAd4/J9qlpO+12sblBg/jC0g7Jcu0yh2fC50I8A5g",
    "iPVlEUAAjxpRfxf6mbVLXpduECIIraCNZZN8QQJ4RscDS95EHyI1naMuo0KpTml5fnpKHhATKJWea1u26w1oaKx2Itbry8dQLR8OMCL/e75XcC",
    "mFklCAqqvCPMgGGs+I6f48O/VbypG5qTcZg4JzpoWlatmWjE82rfRW+J7tlb2xpHBeYOF5oxw9iojzjcYjjFtdv+QqKdUlEoJUoyrS45PG1U4I",
    "etj1Wyg0UnGBYCBG+G9BWhG65tN6yZ8xfy3oogvFDTOgCmeJ/eFQCPgbwIwQxMPFDo8aQ5s7iLCAj0KrTrZ4tDUcz08DBGfyb4OBqoZ7IzyNBW",
    "wtmAIE89MFvRqJD+vHoAUGXgDABEM4JnOi8nByoAnfPDEmgFotPFsjBXwUytPyTGS53kBYnM6mkrLOWUGVb+A7YkkwSPYbjfyyt7cHE5SV/oLX",
    "3Q8RqNoAO9zda6xjHQZfPwRACGiIB4xFhOfp2elpUCXOzkIEXK5Sey5a8ZOkk1OktVlgAc8tdAnAKxVEv99FLhoGEE4IYgkONDE5Oejzf0UIAc",
    "AGDASVnk8opydnQUmjEaR2nrPWnJ0K9ZLPoF68T/mgX/L2hQIPeaCM0R8A9kMS1FOBQKspwvsBgOqGgT7a9dlG+HLoh8Kzs9NzoQbZ8pwMnc6V",
    "45/M51J1qGEU/ISJf08mfva+3QDBKISIR15p6pqvnGe0Gi8EwAeGI0mmU0lpCgJoO8UXOBmXSwq4+DESzkjOGsK6Mxwp/fwPIYHaKXt7/Kv6M3",
    "GcLDV1yfd/ADA6hwjkKR80Gm1YO+WlJRR3LHeu/H6Gmd4rMSXR75H4la0VBK5YIHT3NgAEwlB5w8lZCKDH64itMAxakgz5iuHLi+m9J9JanAgd",
    "KuSn1FsqgdixUu/zYoewMFR8KAgAIV+JgI8OK7RWDRWyEvB0WSUiJnS+DOGBNwxkRUN//0Q5xObLTAr4MHgtuG6oJlcQ7If6NxgC2edDlTvMFI",
    "C2dDI9NlsUqUciynJdwTzakztbr2QadBAjBbUb6geCPaVgf/+/IHQ3IkiGs8AEQSfVUyJlGZ9SaUP3BQcqlUqgjZT6wOnV5lLXF+U84/CVsan2",
    "LwBy4UUe2pGFDUda8P8uyZJDxYHgxeh40OwRAgGMRyEAyEa/MhT0d6Q/8uoEELjbfmB19bOop6DiCYY9ARBYYLCRQH+Ht6NE6vTsIHpmsnj8QP",
    "Wh8r0u4HJ3zQvf0FWK9zaOJwCU9gY3gqWH7Q6Gmgr6AIA0E6ExNvrlgd0wtF44GCn1oV3hw3jy5vWvTA4E8nOgXlr6CmYJv9Mf/h/xVmCV6x27",
    "wgAAAABJRU5ErkJggg==",
}

local B64_ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function base64_decode(text)
    local map = {}
    for i = 1, #B64_ALPHABET do
        map[string.byte(B64_ALPHABET, i)] = i - 1
    end
    local clean = string.gsub(text, "[^%w%+/]", "")
    local out, count = {}, 0
    for i = 1, #clean, 4 do
        local a = map[string.byte(clean, i)] or 0
        local b = map[string.byte(clean, i + 1)] or 0
        local c3 = string.byte(clean, i + 2)
        local c4 = string.byte(clean, i + 3)
        local c = c3 and map[c3] or nil
        local d = c4 and map[c4] or nil
        local n = a * 262144 + b * 4096 + (c or 0) * 64 + (d or 0)
        count = count + 1
        if d ~= nil then
            out[count] = string.char(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
        elseif c ~= nil then
            out[count] = string.char(math.floor(n / 65536) % 256, math.floor(n / 256) % 256)
        else
            out[count] = string.char(math.floor(n / 65536) % 256)
        end
    end
    return table.concat(out)
end

local function prepare_logo()
    local write = envFn("writefile")
    local asset = envFn("getcustomasset") or envFn("getsynasset")
    if not (write and asset) then
        return nil
    end
    local isfile = envFn("isfile")
    local isfolder = envFn("isfolder")
    local makefolder = envFn("makefolder")
    local ok, result = pcall(function()
        if isfolder and makefolder and not isfolder(CONFIG.ConfigFolder) then
            makefolder(CONFIG.ConfigFolder)
        end
        if not (isfile and isfile(CONFIG.LogoFile)) then
            write(CONFIG.LogoFile, base64_decode(table.concat(LOGO_B64_PARTS)))
        end
        return asset(CONFIG.LogoFile)
    end)
    if ok and type(result) == "string" and result ~= "" then
        return result
    end
    return nil
end

local LOGO_IMAGE = prepare_logo()

local Connections = {}

local function connect(signal, fn)
    local c = signal:Connect(fn)
    Connections[#Connections + 1] = c
    return c
end

local function resolveGuiParent()
    if type(Env.gethui) == "function" then
        local ok, ui = pcall(Env.gethui)
        if ok and typeof(ui) == "Instance" then
            return ui
        end
    end
    local probe = Instance.new("Folder")
    local ok = pcall(function()
        probe.Parent = CoreGui
    end)
    local inCore = ok and probe.Parent == CoreGui
    probe:Destroy()
    if inCore then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local GuiParent = resolveGuiParent()

local HEADER_H = 56

local ICONS = {
    Combat = "🎯",
    Visuals = "👀",
    World = "🌍",
    Player = "🏃",
    Settings = "⚙",
    Aimbot = "🎯",
    Targeting = "👥",
    Tuning = "🎚",
    Trigger = "⚡",
    Timing = "⏱",
    Overlays = "👀",
    Style = "🎨",
    Weather = "❄",
    Particles = "✨",
    Fly = "✈",
    Movement = "🏃",
    Interface = "🎨",
    Script = "🧩",
    Configs = "💾",
    Saved = "📂",
    Ragebot = "💥",
    Teleport = "📍",
    ["Spin & Jitter"] = "🌀",
    ["World Texture"] = "🌈",
    Desync = "🌀",
}

local CIRCUS = {
    Red = Color3.fromRGB(255, 64, 96),
    Blue = Color3.fromRGB(64, 156, 255),
    White = Color3.fromRGB(255, 246, 232),
    Yellow = Color3.fromRGB(255, 214, 64),
    Indigo = Color3.fromRGB(50, 36, 110),
}

local CIRCUS_EMOJI = { "🤡", "🎩", "🎭", "🐰", "♟", "🎈", "🎪" }

local CONFETTI_COLORS = {
    CIRCUS.Red,
    CIRCUS.Blue,
    CIRCUS.Yellow,
    Color3.fromRGB(255, 130, 200),
    Color3.fromRGB(120, 240, 220),
}

local Library = {
    ThemeName = "Velarian",
    ThemeOrder = { "Velarian", "Digital Circus", "Normal", "Dark", "Soft", "Pale", "Christmas", "Hearts" },
    FXByTheme = { Velarian = "snow", ["Digital Circus"] = "confetti", Christmas = "snow", Hearts = "hearts" },
    Store = {},
    Elements = {},
    Window = nil,
    Gui = nil,
    FXLayer = nil,
    DecorLayer = nil,
    DecorRoot = nil,
    NotifyHolder = nil,
    Changed = function() end,
    _bound = {},
    _refreshers = {},
    _particles = {},
    _fxKind = nil,
}

Library.Themes = {
    Velarian = {
        Background = Color3.fromRGB(13, 12, 12),
        Surface = Color3.fromRGB(23, 21, 20),
        Raised = Color3.fromRGB(38, 34, 32),
        Accent = Color3.fromRGB(255, 150, 76),
        Accent2 = Color3.fromRGB(255, 200, 120),
        AccentText = Color3.fromRGB(32, 18, 8),
        Text = Color3.fromRGB(244, 237, 228),
        SubText = Color3.fromRGB(160, 150, 141),
        Stroke = Color3.fromRGB(48, 43, 40),
        Knob = Color3.fromRGB(240, 228, 208),
    },
    ["Digital Circus"] = {
        Background = Color3.fromRGB(24, 18, 54),
        Surface = Color3.fromRGB(38, 28, 82),
        Raised = Color3.fromRGB(58, 44, 112),
        Accent = Color3.fromRGB(255, 64, 96),
        Accent2 = Color3.fromRGB(64, 156, 255),
        AccentText = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(255, 246, 232),
        SubText = Color3.fromRGB(190, 174, 236),
        Stroke = Color3.fromRGB(92, 72, 168),
        Knob = Color3.fromRGB(255, 250, 240),
    },
    Normal = {
        Background = Color3.fromRGB(24, 25, 32),
        Surface = Color3.fromRGB(34, 36, 47),
        Raised = Color3.fromRGB(47, 50, 66),
        Accent = Color3.fromRGB(96, 112, 255),
        AccentText = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(236, 238, 248),
        SubText = Color3.fromRGB(146, 150, 172),
        Stroke = Color3.fromRGB(58, 61, 80),
    },
    Dark = {
        Background = Color3.fromRGB(11, 11, 13),
        Surface = Color3.fromRGB(20, 20, 24),
        Raised = Color3.fromRGB(32, 32, 38),
        Accent = Color3.fromRGB(224, 64, 72),
        AccentText = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(240, 240, 242),
        SubText = Color3.fromRGB(140, 140, 150),
        Stroke = Color3.fromRGB(44, 44, 52),
    },
    Soft = {
        Background = Color3.fromRGB(38, 41, 54),
        Surface = Color3.fromRGB(49, 53, 69),
        Raised = Color3.fromRGB(63, 68, 88),
        Accent = Color3.fromRGB(132, 214, 200),
        AccentText = Color3.fromRGB(24, 40, 38),
        Text = Color3.fromRGB(232, 235, 244),
        SubText = Color3.fromRGB(162, 168, 190),
        Stroke = Color3.fromRGB(78, 84, 108),
    },
    Pale = {
        Background = Color3.fromRGB(236, 238, 246),
        Surface = Color3.fromRGB(250, 251, 255),
        Raised = Color3.fromRGB(225, 228, 240),
        Accent = Color3.fromRGB(118, 128, 222),
        AccentText = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(40, 43, 60),
        SubText = Color3.fromRGB(108, 113, 138),
        Stroke = Color3.fromRGB(204, 208, 226),
        Knob = Color3.fromRGB(255, 255, 255),
    },
    Christmas = {
        Background = Color3.fromRGB(13, 36, 27),
        Surface = Color3.fromRGB(20, 50, 37),
        Raised = Color3.fromRGB(30, 67, 49),
        Accent = Color3.fromRGB(212, 42, 52),
        AccentText = Color3.fromRGB(255, 255, 255),
        Text = Color3.fromRGB(246, 250, 246),
        SubText = Color3.fromRGB(170, 201, 181),
        Stroke = Color3.fromRGB(58, 110, 80),
    },
    Hearts = {
        Background = Color3.fromRGB(46, 19, 35),
        Surface = Color3.fromRGB(64, 27, 47),
        Raised = Color3.fromRGB(84, 38, 62),
        Accent = Color3.fromRGB(255, 105, 162),
        AccentText = Color3.fromRGB(60, 10, 30),
        Text = Color3.fromRGB(255, 236, 246),
        SubText = Color3.fromRGB(222, 160, 190),
        Stroke = Color3.fromRGB(120, 60, 92),
    },
}

for _, theme in pairs(Library.Themes) do
    theme.Knob = theme.Knob or theme.Text
    theme.Accent2 = theme.Accent2 or theme.Accent
end

local function themeColor(key)
    return Library.Themes[Library.ThemeName][key]
end

local function bind(inst, prop, key)
    inst[prop] = themeColor(key)
    Library._bound[#Library._bound + 1] = { inst, prop, key }
end

local function onTheme(fn)
    Library._refreshers[#Library._refreshers + 1] = fn
    fn()
end

local function create(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    inst.Parent = parent
    return inst
end

local function corner(inst, radius)
    return create("UICorner", { CornerRadius = UDim.new(0, radius) }, inst)
end

local function stroke(inst, key, thickness)
    local s = create("UIStroke", {
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, inst)
    bind(s, "Color", key or "Stroke")
    return s
end

local function pad(inst, l, t, r, b)
    return create("UIPadding", {
        PaddingLeft = UDim.new(0, l),
        PaddingTop = UDim.new(0, t),
        PaddingRight = UDim.new(0, r),
        PaddingBottom = UDim.new(0, b),
    }, inst)
end

local function label(parent, text, size, colorKey, font)
    local l = create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextSize = size or 14,
        Font = font or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
    bind(l, "TextColor3", colorKey or "Text")
    return l
end

local function viewportSize()
    local cam = Workspace.CurrentCamera
    if cam then
        return cam.ViewportSize
    end
    return Vector2.new(1280, 720)
end

local function isPointerInput(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch
end

local function makeDraggable(handle, target)
    local dragging = false
    local dragInput = nil
    local dragStart = nil
    local startPos = nil
    handle.InputBegan:Connect(function(input)
        if isPointerInput(input) then
            dragging = true
            dragInput = input
            dragStart = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
            local d = input.Position - dragStart
            target.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

local FX = {
    pop = TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    quick = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    soft = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    sweep = TweenInfo.new(0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    fade = TweenInfo.new(0.22, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
    Loops = {},
}

function FX.on()
    return Library.Store.UIAnimations ~= false
end

function FX.tween(inst, info, props)
    if not inst or not inst.Parent then
        return nil
    end
    local t = TweenService:Create(inst, info, props)
    t:Play()
    return t
end

function FX.shine(target, radius)
    if not FX.on() or not target or not target.Parent then
        return
    end
    local overlay = create("Frame", {
        Name = "FXShine",
        BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = target.ZIndex + 5,
        Active = false,
    }, target)
    if radius then
        corner(overlay, radius)
    end
    local grad = create("UIGradient", {
        Rotation = 20,
        Offset = Vector2.new(-1, 0),
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.5, 0.6),
            NumberSequenceKeypoint.new(1, 1),
        }),
    }, overlay)
    FX.tween(grad, FX.sweep, { Offset = Vector2.new(1, 0) })
    task.delay(0.6, function()
        if overlay.Parent then
            overlay:Destroy()
        end
    end)
end

function FX.ring(parent, position, color, from, to)
    if not FX.on() or not parent or not parent.Parent then
        return
    end
    local r = create("Frame", {
        Name = "FXRing",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = position,
        Size = UDim2.fromOffset(from, from),
        BackgroundColor3 = color,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Active = false,
    }, parent)
    create("UICorner", { CornerRadius = UDim.new(0.5, 0) }, r)
    FX.tween(r, FX.sweep, { Size = UDim2.fromOffset(to, to), BackgroundTransparency = 1 })
    task.delay(0.6, function()
        if r.Parent then
            r:Destroy()
        end
    end)
end

function FX.addLoop(inst, info, goal, rest, cond)
    local rec = { inst = inst, info = info, goal = goal, rest = rest, cond = cond, tween = nil }
    FX.Loops[#FX.Loops + 1] = rec
    return rec
end

function FX.stopLoop(rec)
    if rec.tween then
        rec.tween:Cancel()
        rec.tween = nil
    end
    if rec.inst.Parent then
        for k, v in pairs(rec.rest) do
            rec.inst[k] = v
        end
    end
end

function FX.syncLoop(rec)
    local want = FX.on() and (rec.cond == nil or rec.cond())
    if want and not rec.tween and rec.inst.Parent then
        rec.tween = TweenService:Create(rec.inst, rec.info, rec.goal)
        rec.tween:Play()
    elseif not want and rec.tween then
        FX.stopLoop(rec)
    end
end

function FX.syncAll()
    for _, rec in ipairs(FX.Loops) do
        FX.syncLoop(rec)
    end
end

function FX.clear()
    for _, rec in ipairs(FX.Loops) do
        if rec.tween then
            pcall(function()
                rec.tween:Cancel()
            end)
            rec.tween = nil
        end
    end
    FX.Loops = {}
end

function Library:_flash()
    local window = self.Window
    if not FX.on() or not window or not window.Main or not window.Main.Parent then
        return
    end
    local overlay = create("Frame", {
        Name = "FXThemeFlash",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = themeColor("Accent"),
        BackgroundTransparency = 0.7,
        BorderSizePixel = 0,
        ZIndex = 40,
        Active = false,
    }, window.Main)
    corner(overlay, 16)
    FX.tween(overlay, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
    task.delay(0.55, function()
        if overlay.Parent then
            overlay:Destroy()
        end
    end)
end

function Library:SyncAnimations()
    FX.syncAll()
end

function FX.rowFlash(row, intensity)
    if not FX.on() or not row or not row.Parent then
        return
    end
    local overlay = create("Frame", {
        Name = "FXRowFlash",
        BackgroundColor3 = themeColor("Accent"),
        BackgroundTransparency = 1 - (intensity or 0.4),
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 5,
        Active = false,
    }, row)
    corner(overlay, 8)
    FX.tween(overlay, FX.fade, { BackgroundTransparency = 1 })
    task.delay(0.3, function()
        if overlay.Parent then
            overlay:Destroy()
        end
    end)
end

function Library:SetTheme(name)
    if not self.Themes[name] then
        return
    end
    self.ThemeName = name
    local kept = {}
    for _, b in ipairs(self._bound) do
        if b[1].Parent ~= nil then
            b[1][b[2]] = themeColor(b[3])
            kept[#kept + 1] = b
        end
    end
    self._bound = kept
    for _, fn in ipairs(self._refreshers) do
        pcall(fn)
    end
    self:_applyFX()
    self:_applyDecor()
    self:_flash()
end

function Library:_applyFX()
    local kind = self.FXByTheme[self.ThemeName]
    if self._fxKind == kind then
        return
    end
    self._fxKind = kind
    for _, p in ipairs(self._particles) do
        p.inst:Destroy()
    end
    self._particles = {}
    if not kind or not self.FXLayer then
        return
    end
    local rnd = Random.new(7)
    for index = 1, 26 do
        local inst
        local spin = 0
        if kind == "snow" then
            local s = rnd:NextInteger(3, 6)
            inst = create("Frame", {
                Size = UDim2.fromOffset(s, s),
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = rnd:NextNumber(0.25, 0.65),
            }, self.FXLayer)
            corner(inst, 3)
        elseif kind == "confetti" then
            if index % 4 == 0 then
                inst = create("TextLabel", {
                    BackgroundTransparency = 1,
                    Text = CIRCUS_EMOJI[rnd:NextInteger(1, #CIRCUS_EMOJI)],
                    TextSize = rnd:NextInteger(16, 22),
                    TextTransparency = rnd:NextNumber(0.25, 0.5),
                    Size = UDim2.fromOffset(24, 24),
                }, self.FXLayer)
                spin = rnd:NextNumber(-25, 25)
            else
                inst = create("Frame", {
                    Size = UDim2.fromOffset(rnd:NextInteger(4, 7), rnd:NextInteger(8, 12)),
                    BorderSizePixel = 0,
                    BackgroundColor3 = CONFETTI_COLORS[rnd:NextInteger(1, #CONFETTI_COLORS)],
                    BackgroundTransparency = rnd:NextNumber(0.1, 0.4),
                    Rotation = rnd:NextInteger(0, 180),
                }, self.FXLayer)
                spin = rnd:NextNumber(-90, 90)
            end
        else
            inst = create("TextLabel", {
                BackgroundTransparency = 1,
                Text = "♥",
                Font = Enum.Font.GothamBold,
                TextSize = rnd:NextInteger(10, 20),
                TextColor3 = Color3.fromRGB(255, 120, 170),
                TextTransparency = rnd:NextNumber(0.35, 0.75),
                Size = UDim2.fromOffset(20, 20),
            }, self.FXLayer)
        end
        self._particles[#self._particles + 1] = {
            inst = inst,
            x = rnd:NextNumber(),
            y = rnd:NextNumber(),
            speed = rnd:NextNumber(0.04, 0.12),
            sway = rnd:NextNumber(0.5, 2),
            phase = rnd:NextNumber(0, 6.28),
            dir = (kind == "hearts") and -1 or 1,
            spin = spin,
        }
    end
end

function Library:_applyDecor()
    if self.DecorRoot then
        self.DecorRoot:Destroy()
        self.DecorRoot = nil
    end
    if not self.DecorLayer or self.ThemeName ~= "Digital Circus" then
        return
    end
    local root = create("Frame", {
        Name = "Circus",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
    }, self.DecorLayer)
    self.DecorRoot = root

    local awning = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(20, 0),
        Size = UDim2.new(1, -40, 0, 7),
    }, root)
    local stripes = 30
    for i = 1, stripes do
        create("Frame", {
            BorderSizePixel = 0,
            Position = UDim2.fromScale((i - 1) / stripes, 0),
            Size = UDim2.fromScale(1 / stripes, 1),
            BackgroundColor3 = (i % 2 == 1) and CIRCUS.Red or CIRCUS.White,
        }, awning)
    end
    for i = 2, stripes, 4 do
        local bell = create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new((i - 0.5) / stripes, 0, 1, 1),
            Size = UDim2.fromOffset(8, 8),
            BorderSizePixel = 0,
            BackgroundColor3 = CIRCUS.Yellow,
        }, awning)
        corner(bell, 4)
    end

    local split = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, HEADER_H - 2),
        Size = UDim2.new(1, 0, 0, 3),
    }, root)
    create("Frame", {
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0.5, 1),
        BackgroundColor3 = CIRCUS.Red,
    }, split)
    create("Frame", {
        BorderSizePixel = 0,
        Position = UDim2.fromScale(0.5, 0),
        Size = UDim2.fromScale(0.5, 1),
        BackgroundColor3 = CIRCUS.Blue,
    }, split)

    local checker = create("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 20, 1, 0),
        Size = UDim2.new(1, -40, 0, 8),
    }, root)
    local cols = 48
    for r = 0, 1 do
        for c = 0, cols - 1 do
            create("Frame", {
                BorderSizePixel = 0,
                Position = UDim2.fromScale(c / cols, r * 0.5),
                Size = UDim2.fromScale(1 / cols, 0.5),
                BackgroundColor3 = ((r + c) % 2 == 0) and CIRCUS.White or CIRCUS.Indigo,
            }, checker)
        end
    end
end

function Library:Notify(title, text, duration)
    if not self.NotifyHolder then
        return
    end
    local card = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
    }, self.NotifyHolder)
    bind(card, "BackgroundColor3", "Surface")
    corner(card, 12)
    local cardStroke = stroke(card, "Accent", 1)
    pad(card, 14, 10, 14, 10)
    create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, card)
    local t = label(card, title, 13, "Text", Enum.Font.GothamBold)
    t.Size = UDim2.new(1, 0, 0, 16)
    t.LayoutOrder = 1
    local d = label(card, text, 12, "SubText")
    d.Size = UDim2.new(1, 0, 0, 0)
    d.AutomaticSize = Enum.AutomaticSize.Y
    d.TextWrapped = true
    d.TextTruncate = Enum.TextTruncate.None
    d.TextYAlignment = Enum.TextYAlignment.Top
    d.LayoutOrder = 2
    if FX.on() then
        card.BackgroundTransparency = 1
        cardStroke.Transparency = 1
        cardStroke.Thickness = 3
        t.TextTransparency = 1
        d.TextTransparency = 1
        FX.tween(card, FX.soft, { BackgroundTransparency = 0 })
        FX.tween(cardStroke, FX.sweep, { Transparency = 0, Thickness = 1 })
        FX.tween(t, FX.soft, { TextTransparency = 0 })
        FX.tween(d, FX.soft, { TextTransparency = 0 })
    end
    task.delay(duration or 4, function()
        if not card.Parent then
            return
        end
        if FX.on() then
            FX.tween(card, FX.fade, { BackgroundTransparency = 1 })
            FX.tween(cardStroke, FX.fade, { Transparency = 1 })
            FX.tween(t, FX.fade, { TextTransparency = 1 })
            FX.tween(d, FX.fade, { TextTransparency = 1 })
            task.delay(0.25, function()
                if card.Parent then
                    card:Destroy()
                end
            end)
        else
            card:Destroy()
        end
    end)
end

function Library:Destroy()
    FX.clear()
    if self.Gui then
        self.Gui:Destroy()
        self.Gui = nil
    end
end

local Card = {}
Card.__index = Card

function Card:_row(height, name, auto)
    self.Count = self.Count + 1
    local order = self.Count * 2
    local divider
    if self.Count > 1 then
        divider = create("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundTransparency = 1,
            LayoutOrder = order - 1,
        }, self.Body)
        local line = create("Frame", {
            Position = UDim2.fromOffset(14, 0),
            Size = UDim2.new(1, -28, 1, 0),
            BorderSizePixel = 0,
        }, divider)
        bind(line, "BackgroundColor3", "Stroke")
    end
    local row = create("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LayoutOrder = order,
    }, self.Body)
    if auto then
        row.AutomaticSize = Enum.AutomaticSize.Y
        row.ClipsDescendants = true
    end
    self.Rows[#self.Rows + 1] = { Row = row, Divider = divider, Name = string.lower(name or "") }
    return row
end

function Card:AddToggle(opts)
    local row = self:_row(44, opts.Name)
    local lbl = label(row, opts.Name, 14)
    lbl.Position = UDim2.fromOffset(14, 0)
    lbl.Size = UDim2.new(1, -78, 1, 0)
    local pill = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(46, 26),
        BorderSizePixel = 0,
    }, row)
    corner(pill, 13)
    stroke(pill, "Stroke", 1)
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.fromOffset(13, 13),
        BorderSizePixel = 0,
    }, pill)
    corner(knob, 10)
    local click = create("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        Size = UDim2.fromScale(1, 1),
    }, row)
    local pulseLoop = FX.addLoop(pill, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { BackgroundTransparency = 0.3 }, { BackgroundTransparency = 0 }, nil)

    local element = { Flag = opts.Flag }
    local value = false

    local function render(animate)
        local pillColor = value and themeColor("Accent") or themeColor("Raised")
        local knobColor = themeColor("Knob")
        local pos = value and UDim2.fromOffset(33, 13) or UDim2.fromOffset(13, 13)
        pulseLoop.cond = function()
            return value
        end
        if animate and FX.on() then
            TweenService:Create(knob, FX.pop, { Position = pos, BackgroundColor3 = knobColor }):Play()
            TweenService:Create(pill, FX.quick, { BackgroundColor3 = pillColor }):Play()
            knob.Size = UDim2.fromOffset(25, 25)
            TweenService:Create(knob, FX.pop, { Size = UDim2.fromOffset(20, 20) }):Play()
            FX.ring(pill, pos, value and themeColor("Accent") or themeColor("SubText"), 16, 64)
            FX.shine(pill, 13)
            FX.rowFlash(row, value and 0.45 or 0.2)
        elseif animate then
            local info = TweenInfo.new(0.12)
            TweenService:Create(knob, info, { Position = pos, BackgroundColor3 = knobColor }):Play()
            TweenService:Create(pill, info, { BackgroundColor3 = pillColor }):Play()
        else
            pill.BackgroundColor3 = pillColor
            knob.Position = pos
            knob.BackgroundColor3 = knobColor
        end
        FX.syncLoop(pulseLoop)
    end

    function element:Set(v, silent)
        value = v and true or false
        Library.Store[opts.Flag] = value
        render(not silent)
        Library.Changed()
        if not silent and opts.Callback then
            task.spawn(opts.Callback, value)
        end
    end

    function element:Get()
        return value
    end

    click.MouseButton1Click:Connect(function()
        element:Set(not value)
    end)
    onTheme(function()
        render(false)
    end)
    Library.Elements[opts.Flag] = element

    local default = opts.Default
    if default == nil then
        default = Library.Store[opts.Flag]
    end
    element:Set(default or false, true)
    return element
end

function Card:AddSlider(opts)
    local wide = Library.Window.Wide
    local row = self:_row(wide and 44 or 60, opts.Name)
    local min, max = opts.Min, opts.Max
    local inc = opts.Increment or 1
    local suffix = opts.Suffix or ""
    local scroll = self.Page.Scroll

    local lbl = label(row, opts.Name, 14)
    local box = create("Frame", {
        Size = UDim2.fromOffset(64, 26),
        BorderSizePixel = 0,
    }, row)
    bind(box, "BackgroundColor3", "Raised")
    corner(box, 9)
    stroke(box, "Stroke", 1)
    local val = label(box, "", 12, "Text")
    val.Size = UDim2.fromScale(1, 1)
    val.TextXAlignment = Enum.TextXAlignment.Center
    val.TextTruncate = Enum.TextTruncate.None
    local hit = create("TextButton", { BackgroundTransparency = 1, Text = "" }, row)
    if wide then
        lbl.Position = UDim2.fromOffset(14, 0)
        lbl.Size = UDim2.new(0.4, -14, 1, 0)
        box.AnchorPoint = Vector2.new(1, 0.5)
        box.Position = UDim2.new(1, -14, 0.5, 0)
        hit.AnchorPoint = Vector2.new(0, 0.5)
        hit.Position = UDim2.new(0.4, 0, 0.5, 0)
        hit.Size = UDim2.new(0.6, -90, 0, 28)
    else
        lbl.Position = UDim2.fromOffset(14, 6)
        lbl.Size = UDim2.new(1, -96, 0, 22)
        box.AnchorPoint = Vector2.new(1, 0)
        box.Position = UDim2.new(1, -14, 0, 6)
        hit.Position = UDim2.fromOffset(14, 32)
        hit.Size = UDim2.new(1, -28, 0, 24)
    end

    local track = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 8, 0.5, 0),
        Size = UDim2.new(1, -16, 0, 6),
        BorderSizePixel = 0,
    }, hit)
    corner(track, 3)
    bind(track, "BackgroundColor3", "Raised")
    local fill = create("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
    corner(fill, 3)
    local grad = create("UIGradient", {}, fill)
    onTheme(function()
        grad.Color = ColorSequence.new(themeColor("Accent"), themeColor("Accent2"))
    end)
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        BorderSizePixel = 0,
    }, fill)
    corner(knob, 8)
    bind(knob, "BackgroundColor3", "Knob")
    local knobStroke = stroke(knob, "Accent", 2)
    local function growKnob(on)
        if FX.on() then
            FX.tween(knob, FX.pop, { Size = on and UDim2.fromOffset(22, 22) or UDim2.fromOffset(16, 16) })
            FX.tween(knobStroke, FX.quick, { Thickness = on and 3 or 2 })
        end
    end

    local element = { Flag = opts.Flag }
    local value = min

    local function snap(v)
        v = math.clamp(v, min, max)
        v = min + math.floor((v - min) / inc + 0.5) * inc
        v = math.clamp(v, min, max)
        return tonumber(string.format("%.4f", v))
    end

    local function render()
        fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
        local text
        if inc >= 1 then
            text = string.format("%.0f", value)
        else
            text = string.format("%.2f", value)
        end
        val.Text = text .. suffix
    end

    function element:Set(v, silent)
        v = tonumber(v)
        if not v then
            return
        end
        value = snap(v)
        Library.Store[opts.Flag] = value
        render()
        if not silent and opts.Callback then
            task.spawn(opts.Callback, value)
        end
    end

    function element:Get()
        return value
    end

    local activeInput = nil
    local function updateFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        element:Set(min + (max - min) * rel)
    end
    hit.InputBegan:Connect(function(input)
        if isPointerInput(input) then
            activeInput = input
            scroll.ScrollingEnabled = false
            updateFromX(input.Position.X)
            growKnob(true)
            FX.rowFlash(row, 0.3)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input == activeInput) then
            updateFromX(input.Position.X)
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if activeInput and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            activeInput = nil
            scroll.ScrollingEnabled = true
            growKnob(false)
        end
    end)

    Library.Elements[opts.Flag] = element
    local default = opts.Default
    if default == nil then
        default = Library.Store[opts.Flag]
    end
    element:Set(default or min, true)
    return element
end

function Card:AddDropdown(opts)
    local row = self:_row(44, opts.Name, true)
    create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, row)

    local header = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 1,
    }, row)
    local name = label(header, opts.Name, 14)
    name.Position = UDim2.fromOffset(14, 0)
    name.Size = UDim2.new(0.45, -14, 1, 0)
    local btn = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.new(0.55, -20, 0, 30),
        BorderSizePixel = 0,
    }, header)
    bind(btn, "BackgroundColor3", "Raised")
    corner(btn, 10)
    stroke(btn, "Stroke", 1)
    local cur = label(btn, "", 13, "Text")
    cur.Position = UDim2.fromOffset(10, 0)
    cur.Size = UDim2.new(1, -32, 1, 0)
    local arrow = label(btn, ">", 12, "SubText", Enum.Font.GothamBold)
    arrow.TextXAlignment = Enum.TextXAlignment.Center
    arrow.AnchorPoint = Vector2.new(1, 0.5)
    arrow.Position = UDim2.new(1, -6, 0.5, 0)
    arrow.Size = UDim2.fromOffset(18, 18)
    arrow.Rotation = 90

    local optionsFrame = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Visible = false,
        LayoutOrder = 2,
    }, row)
    create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, optionsFrame)
    pad(optionsFrame, 0, 0, 0, 6)

    local element = { Flag = opts.Flag }
    local options = opts.Options or {}
    local value = nil
    local buttons = {}
    local open = false

    local function inList(v)
        for _, o in ipairs(options) do
            if o == v then
                return true
            end
        end
        return false
    end

    local function repaint()
        for _, b in ipairs(buttons) do
            b.inst.TextColor3 = (b.opt == value) and themeColor("Accent") or themeColor("Text")
        end
    end

    local function setOpen(v)
        open = v
        optionsFrame.Visible = v
        if FX.on() then
            FX.tween(arrow, FX.pop, { Rotation = v and 270 or 90 })
            FX.rowFlash(row, 0.28)
            if v then
                for i, b in ipairs(buttons) do
                    b.inst.TextTransparency = 1
                    task.delay(math.min((i - 1) * 0.025, 0.3), function()
                        if b.inst.Parent then
                            FX.tween(b.inst, FX.fade, { TextTransparency = 0 })
                        end
                    end)
                end
            end
        else
            arrow.Rotation = v and 270 or 90
        end
    end

    function element:Set(v, silent)
        if v ~= nil and not inList(v) then
            return
        end
        value = v
        if opts.Flag then
            Library.Store[opts.Flag] = v
        end
        cur.Text = (value ~= nil) and tostring(value) or "None"
        if not silent and FX.on() then
            cur.TextTransparency = 1
            FX.tween(cur, FX.fade, { TextTransparency = 0 })
        end
        repaint()
        Library.Changed()
        if not silent and opts.Callback then
            task.spawn(opts.Callback, value)
        end
    end

    function element:Get()
        return value
    end

    local function rebuild()
        for _, b in ipairs(buttons) do
            b.inst:Destroy()
        end
        buttons = {}
        for i, optName in ipairs(options) do
            local b = create("TextButton", {
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = tostring(optName),
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                AutoButtonColor = false,
                LayoutOrder = i,
            }, optionsFrame)
            pad(b, 14, 0, 14, 0)
            b.MouseButton1Click:Connect(function()
                FX.shine(b, 6)
                FX.rowFlash(row, 0.3)
                element:Set(optName)
                setOpen(false)
            end)
            buttons[#buttons + 1] = { inst = b, opt = optName }
        end
        repaint()
    end

    function element:SetOptions(list)
        options = list
        rebuild()
        if value ~= nil and not inList(value) then
            value = nil
        end
        if value == nil then
            element:Set(options[1], true)
        else
            repaint()
        end
    end

    header.MouseButton1Click:Connect(function()
        setOpen(not open)
    end)
    onTheme(repaint)
    rebuild()
    if opts.Flag then
        Library.Elements[opts.Flag] = element
    end

    local initial = opts.Default
    if initial == nil and opts.Flag then
        initial = Library.Store[opts.Flag]
    end
    if initial == nil then
        initial = options[1]
    end
    element:Set(initial, true)
    return element
end

function Card:AddButton(opts)
    local row = self:_row(50, opts.Name)
    local btn = create("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, -28, 0, 34),
        BorderSizePixel = 0,
        Text = opts.Name,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        AutoButtonColor = false,
    }, row)
    bind(btn, "BackgroundColor3", "Raised")
    bind(btn, "TextColor3", "Text")
    corner(btn, 10)
    local btnStroke = stroke(btn, "Stroke", 1)
    local scale = create("UIScale", { Name = "FXScale", Scale = 1 }, btn)
    btn.MouseButton1Down:Connect(function()
        if FX.on() then
            FX.tween(scale, FX.quick, { Scale = 0.95 })
            FX.tween(btnStroke, FX.quick, { Color = themeColor("Accent") })
        end
    end)
    btn.MouseLeave:Connect(function()
        if FX.on() and scale.Scale ~= 1 then
            FX.tween(scale, FX.quick, { Scale = 1 })
            FX.tween(btnStroke, FX.soft, { Color = themeColor("Stroke") })
        end
    end)
    btn.MouseButton1Click:Connect(function()
        if FX.on() then
            FX.tween(scale, FX.pop, { Scale = 1 })
            FX.tween(btnStroke, FX.soft, { Color = themeColor("Stroke") })
            FX.shine(btn, 10)
            FX.rowFlash(row, 0.35)
        end
        if opts.Callback then
            task.spawn(opts.Callback)
        end
    end)
    return btn
end

function Card:AddTextbox(opts)
    local row = self:_row(48, opts.Name)
    local lbl = label(row, opts.Name, 14)
    lbl.Position = UDim2.fromOffset(14, 0)
    lbl.Size = UDim2.new(0.4, -14, 1, 0)
    local box = create("TextBox", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.new(0.6, -20, 0, 30),
        BorderSizePixel = 0,
        Text = opts.Default or "",
        PlaceholderText = opts.Placeholder or "",
        ClearTextOnFocus = false,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)
    bind(box, "BackgroundColor3", "Raised")
    bind(box, "TextColor3", "Text")
    bind(box, "PlaceholderColor3", "SubText")
    corner(box, 10)
    stroke(box, "Stroke", 1)
    pad(box, 10, 0, 10, 0)
    local element = {}
    function element:Get()
        return box.Text
    end
    function element:Set(t)
        box.Text = t
    end
    box.FocusLost:Connect(function()
        if opts.Callback then
            task.spawn(opts.Callback, box.Text)
        end
    end)
    return element
end

function Card:Flash(delay)
    local s = self.Stroke
    if not s or not FX.on() then
        return
    end
    task.delay(delay or 0, function()
        if not s.Parent then
            return
        end
        s.Color = themeColor("Accent")
        s.Thickness = 2
        FX.tween(s, FX.sweep, { Color = themeColor("Stroke"), Thickness = 1 })
    end)
end

function Card:AddLabel(opts)
    local row = self:_row(opts.Height or 40, opts.Name or "label", true)
    pad(row, 0, 10, 0, 10)
    local lbl = label(row, opts.Text or "", 12, opts.Color or "SubText")
    lbl.Position = UDim2.fromOffset(14, 0)
    lbl.Size = UDim2.new(1, -28, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.TextWrapped = true
    lbl.TextTruncate = Enum.TextTruncate.None
    lbl.TextYAlignment = Enum.TextYAlignment.Top
    local element = {}
    function element:Set(text)
        lbl.Text = tostring(text)
    end
    return element
end

function Card:AddProgress(opts)
    local row = self:_row(66, opts.Name or "progress")
    local scroll = self.Page.Scroll

    local function clock(sec)
        sec = math.max(0, math.floor((tonumber(sec) or 0) + 0.5))
        return string.format("%d:%02d", math.floor(sec / 60), sec % 60)
    end

    local title = label(row, opts.Title or "Nothing playing", 14, "Text", Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(14, 8)
    title.Size = UDim2.new(1, -112, 0, 22)
    local timeLbl = label(row, "0:00 / 0:00", 12, "SubText")
    timeLbl.AnchorPoint = Vector2.new(1, 0)
    timeLbl.Position = UDim2.new(1, -14, 0, 8)
    timeLbl.Size = UDim2.fromOffset(92, 22)
    timeLbl.TextXAlignment = Enum.TextXAlignment.Right

    local hit = create("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        Position = UDim2.fromOffset(14, 34),
        Size = UDim2.new(1, -28, 0, 26),
    }, row)
    local track = create("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 6, 0.5, 0),
        Size = UDim2.new(1, -12, 0, 6),
        BorderSizePixel = 0,
    }, hit)
    corner(track, 3)
    bind(track, "BackgroundColor3", "Raised")
    local fill = create("Frame", { Size = UDim2.new(0, 0, 1, 0), BorderSizePixel = 0 }, track)
    corner(fill, 3)
    local grad = create("UIGradient", {}, fill)
    onTheme(function()
        grad.Color = ColorSequence.new(themeColor("Accent"), themeColor("Accent2"))
    end)
    local knob = create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        BorderSizePixel = 0,
    }, fill)
    corner(knob, 7)
    bind(knob, "BackgroundColor3", "Knob")
    stroke(knob, "Accent", 2)

    local element = { Dragging = false, Fraction = 0 }

    function element:SetFraction(f)
        f = math.clamp(tonumber(f) or 0, 0, 1)
        element.Fraction = f
        fill.Size = UDim2.new(f, 0, 1, 0)
    end

    function element:SetTitle(text)
        title.Text = tostring(text)
    end

    function element:SetTime(current, total)
        timeLbl.Text = clock(current) .. " / " .. clock(total)
    end

    local activeInput = nil
    local function fractionFromX(x)
        return math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
    end
    local function growKnob(on)
        if FX.on() then
            FX.tween(knob, FX.pop, { Size = on and UDim2.fromOffset(20, 20) or UDim2.fromOffset(14, 14) })
        end
    end
    hit.InputBegan:Connect(function(input)
        if isPointerInput(input) then
            activeInput = input
            element.Dragging = true
            scroll.ScrollingEnabled = false
            element:SetFraction(fractionFromX(input.Position.X))
            growKnob(true)
        end
    end)
    connect(UserInputService.InputChanged, function(input)
        if activeInput and (input.UserInputType == Enum.UserInputType.MouseMovement or input == activeInput) then
            element:SetFraction(fractionFromX(input.Position.X))
        end
    end)
    connect(UserInputService.InputEnded, function(input)
        if activeInput and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            activeInput = nil
            element.Dragging = false
            scroll.ScrollingEnabled = true
            growKnob(false)
            if opts.OnSeek then
                task.spawn(opts.OnSeek, element.Fraction)
            end
        end
    end)
    return element
end

function Card:AddButtonRow(opts)
    local row = self:_row(50, opts.Name or "buttons")
    local holder = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 8),
        Size = UDim2.new(1, -28, 0, 34),
    }, row)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, holder)
    local n = #opts.Buttons
    local made = {}
    for i, def in ipairs(opts.Buttons) do
        local baseSize = def.TextSize or 14
        local b = create("TextButton", {
            Size = UDim2.new(1 / n, -(8 * (n - 1)) / n, 1, 0),
            BorderSizePixel = 0,
            Text = def.Text,
            Font = Enum.Font.GothamBold,
            TextSize = baseSize,
            AutoButtonColor = false,
            LayoutOrder = i,
        }, holder)
        bind(b, "BackgroundColor3", "Raised")
        bind(b, "TextColor3", "Text")
        corner(b, 10)
        stroke(b, "Stroke", 1)
        b.MouseButton1Click:Connect(function()
            if FX.on() then
                b.TextSize = baseSize + 6
                FX.tween(b, FX.pop, { TextSize = baseSize })
                FX.shine(b, 10)
            end
            if def.Callback then
                task.spawn(def.Callback)
            end
        end)
        made[i] = b
    end
    return made
end

local Page = {}
Page.__index = Page

function Page:Reveal()
    if not FX.on() or not self.Scroll then
        return
    end
    self.Scroll.Position = UDim2.fromOffset(0, 14)
    FX.tween(self.Scroll, FX.soft, { Position = UDim2.fromOffset(0, 0) })
    local shown = 0
    for _, card in ipairs(self.Cards) do
        if card.Frame.Visible then
            card:Flash(shown * 0.06)
            shown = shown + 1
        end
    end
end

function Page:SetColumns(two)
    self.Two = two
    self.Cols[1].Size = two and UDim2.new(0.5, -6, 0, 0) or UDim2.new(1, 0, 0, 0)
    self.Cols[2].Visible = two
    for _, card in ipairs(self.Cards) do
        card.Frame.Parent = two and self.Cols[card.Col] or self.Cols[1]
    end
end

function Page:AddCard(title, col)
    local icon = ICONS[title] or ""
    local card = setmetatable({
        Page = self,
        Count = 0,
        Rows = {},
        Col = col or 1,
        TitleLower = string.lower(title),
    }, Card)
    self.Cards[#self.Cards + 1] = card
    local window = self.Group.Window
    window.Cards[#window.Cards + 1] = card

    card.Frame = create("Frame", {
        Name = title,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        LayoutOrder = #self.Cards,
    }, nil)
    bind(card.Frame, "BackgroundColor3", "Surface")
    corner(card.Frame, 14)
    card.Stroke = stroke(card.Frame, "Stroke", 1)
    create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card.Frame)

    local head = create("TextButton", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        LayoutOrder = 1,
    }, card.Frame)
    local ic = create("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.fromOffset(22, 44),
        Text = icon,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
    }, head)
    bind(ic, "TextColor3", "Accent")
    local t = label(head, string.upper(title), 13, "Text", Enum.Font.GothamBold)
    t.Position = UDim2.fromOffset(42, 0)
    t.Size = UDim2.new(1, -76, 1, 0)
    local chev = label(head, ">", 14, "SubText", Enum.Font.GothamBold)
    chev.TextXAlignment = Enum.TextXAlignment.Center
    chev.AnchorPoint = Vector2.new(1, 0.5)
    chev.Position = UDim2.new(1, -12, 0.5, 0)
    chev.Size = UDim2.fromOffset(20, 20)
    chev.Rotation = 90

    card.Body = create("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
    }, card.Frame)
    create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card.Body)
    pad(card.Body, 0, 0, 0, 6)

    head.MouseButton1Click:Connect(function()
        local open = not card.Body.Visible
        card.Body.Visible = open
        if FX.on() then
            FX.tween(chev, FX.pop, { Rotation = open and 90 or 0 })
            FX.shine(head, 14)
        else
            chev.Rotation = open and 90 or 0
        end
    end)

    card.Frame.Parent = (self.Two and self.Cols[card.Col]) or self.Cols[1]
    return card
end

function Library:CreateWindow(opts)
    local window = { Groups = {}, Cards = {}, ActiveGroup = nil, Active = false, Shown = true }
    self.Window = window
    local vs = viewportSize()
    local baseW = math.clamp(vs.X - 24, 330, 800)
    local baseH = math.clamp(vs.Y - 40, 250, 480)
    local railW = (baseW < 560) and 52 or 64
    local rightW = (baseW < 560) and 138 or 250
    window.Wide = baseW >= 680
    window.TwoNow = window.Wide

    local gui = Instance.new("ScreenGui")
    gui.Name = "Velarian"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 10000
    gui.Parent = GuiParent
    self.Gui = gui

    local main = create("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(baseW, baseH),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Active = true,
    }, gui)
    bind(main, "BackgroundColor3", "Background")
    corner(main, 16)
    local mainStroke = stroke(main, "Stroke", 1)
    local mainScale = create("UIScale", { Name = "FXScale", Scale = 1 }, main)
    window.Main = main

    self.FXLayer = create("Frame", {
        Name = "FX",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 1,
        ClipsDescendants = true,
    }, main)
    self.DecorLayer = create("Frame", {
        Name = "Decor",
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 20,
    }, main)

    local top = create("Frame", {
        Name = "Top",
        Size = UDim2.new(1, 0, 0, HEADER_H),
        BackgroundTransparency = 1,
        ZIndex = 3,
        Active = true,
    }, main)

    local left = create("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -(rightW + 14), 1, 0),
    }, top)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, left)

    local logo = create("Frame", {
        Name = "Logo",
        Size = UDim2.fromOffset(36, 36),
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, left)
    bind(logo, "BackgroundColor3", "Raised")
    corner(logo, 10)
    if opts.LogoImage then
        local img = create("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = opts.LogoImage,
            ScaleType = Enum.ScaleType.Crop,
        }, logo)
        corner(img, 10)
    else
        local lt = create("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "V",
            Font = Enum.Font.GothamBlack,
            TextSize = 20,
        }, logo)
        bind(lt, "TextColor3", "Accent")
    end

    local title = create("TextLabel", {
        BackgroundTransparency = 1,
        Text = opts.Title or "",
        Font = Enum.Font.GothamBlack,
        TextSize = (baseW < 560) and 17 or 20,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        LayoutOrder = 2,
    }, left)
    bind(title, "TextColor3", "Text")
    local titleGrad = create("UIGradient", {}, title)
    onTheme(function()
        titleGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.42, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(0.5, themeColor("Accent2")),
            ColorSequenceKeypoint.new(0.58, Color3.new(1, 1, 1)),
            ColorSequenceKeypoint.new(1, Color3.new(1, 1, 1)),
        })
    end)
    FX.addLoop(titleGrad, TweenInfo.new(2.6, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
        { Offset = Vector2.new(1, 0) }, { Offset = Vector2.new(-1, 0) })

    local slash = create("TextLabel", {
        BackgroundTransparency = 1,
        Text = "/",
        Font = Enum.Font.GothamMedium,
        TextSize = 18,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        LayoutOrder = 3,
    }, left)
    bind(slash, "TextColor3", "SubText")

    local gameLabel = create("TextLabel", {
        BackgroundTransparency = 1,
        Text = opts.Game or "",
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        LayoutOrder = 4,
    }, left)
    bind(gameLabel, "TextColor3", "SubText")

    local versionPill = create("Frame", {
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        LayoutOrder = 5,
    }, left)
    bind(versionPill, "BackgroundColor3", "Surface")
    corner(versionPill, 12)
    stroke(versionPill, "Stroke", 1)
    pad(versionPill, 10, 0, 10, 0)
    local versionText = create("TextLabel", {
        BackgroundTransparency = 1,
        Text = opts.Version or "",
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.new(0, 0, 1, 0),
    }, versionPill)
    bind(versionText, "TextColor3", "SubText")

    local statusPill = create("Frame", {
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BorderSizePixel = 0,
        LayoutOrder = 6,
    }, left)
    bind(statusPill, "BackgroundColor3", "Surface")
    corner(statusPill, 12)
    stroke(statusPill, "Stroke", 1)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, statusPill)
    pad(statusPill, 10, 0, 12, 0)
    local dot = create("Frame", {
        Size = UDim2.fromOffset(8, 8),
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, statusPill)
    corner(dot, 4)
    local statusText = create("TextLabel", {
        BackgroundTransparency = 1,
        Text = "Idle",
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 24),
        LayoutOrder = 2,
    }, statusPill)
    bind(statusText, "TextColor3", "Text")

    local dotLoop = FX.addLoop(dot, TweenInfo.new(0.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { BackgroundTransparency = 0.65 }, { BackgroundTransparency = 0 }, function()
            return window.Active
        end)
    local function paintStatus()
        statusText.Text = window.Active and "Active" or "Idle"
        dot.BackgroundColor3 = window.Active and themeColor("Accent") or themeColor("SubText")
        FX.syncLoop(dotLoop)
    end
    onTheme(paintStatus)

    function window:SetActive(active)
        window.Active = active and true or false
        paintStatus()
    end

    local right = create("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        Size = UDim2.fromOffset(rightW - 14, 34),
        BackgroundTransparency = 1,
    }, top)
    create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, right)

    local searchFrame = create("Frame", {
        Size = UDim2.fromOffset(rightW - 14 - 34 - 8, 34),
        BorderSizePixel = 0,
        LayoutOrder = 1,
    }, right)
    bind(searchFrame, "BackgroundColor3", "Surface")
    corner(searchFrame, 17)
    stroke(searchFrame, "Stroke", 1)
    local searchInset = 12
    if baseW >= 560 then
        create("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.fromOffset(20, 34),
            Text = "🔍",
            TextSize = 14,
        }, searchFrame)
        searchInset = 34
    end
    local searchBox = create("TextBox", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(searchInset, 0),
        Size = UDim2.new(1, -(searchInset + 10), 1, 0),
        Text = "",
        PlaceholderText = "Search",
        ClearTextOnFocus = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, searchFrame)
    bind(searchBox, "TextColor3", "Text")
    bind(searchBox, "PlaceholderColor3", "SubText")

    local hideBtn = create("TextButton", {
        Name = "Hide",
        Size = UDim2.fromOffset(34, 34),
        Text = "-",
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        LayoutOrder = 2,
    }, right)
    bind(hideBtn, "BackgroundColor3", "Surface")
    bind(hideBtn, "TextColor3", "Text")
    corner(hideBtn, 12)
    stroke(hideBtn, "Stroke", 1)
    hideBtn.MouseButton1Click:Connect(function()
        FX.shine(hideBtn, 12)
        window:SetVisible(false)
    end)
    makeDraggable(top, main)

    local underline = create("Frame", {
        Name = "Underline",
        Position = UDim2.new(0, 14, 0, HEADER_H - 2),
        Size = UDim2.new(1, -28, 0, 2),
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(1, 1, 1),
        ZIndex = 3,
    }, top)
    local underGrad = create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.85),
            NumberSequenceKeypoint.new(0.5, 0.05),
            NumberSequenceKeypoint.new(1, 0.85),
        }),
    }, underline)
    onTheme(function()
        underGrad.Color = ColorSequence.new(themeColor("Accent"), themeColor("Accent2"))
    end)
    FX.addLoop(underGrad, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Offset = Vector2.new(0.6, 0) }, { Offset = Vector2.new(-0.6, 0) })

    local rail = create("ScrollingFrame", {
        Name = "Rail",
        Position = UDim2.fromOffset(0, HEADER_H),
        Size = UDim2.new(0, railW, 1, -HEADER_H),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ZIndex = 2,
    }, main)
    create("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, rail)
    pad(rail, 0, 6, 0, 6)

    local content = create("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(railW, HEADER_H),
        Size = UDim2.new(1, -railW, 1, -HEADER_H),
        BackgroundTransparency = 1,
        ZIndex = 2,
    }, main)

    local notifyW = math.min(300, baseW - 20)
    self.NotifyHolder = create("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 12),
        Size = UDim2.fromOffset(notifyW, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 50,
    }, gui)
    create("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
    }, self.NotifyHolder)

    local fab = create("TextButton", {
        Name = "Fab",
        Size = UDim2.fromOffset(46, 46),
        Position = UDim2.new(0, 14, 0.5, -23),
        Text = opts.LogoImage and "" or "V",
        Font = Enum.Font.GothamBlack,
        TextSize = 22,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        ZIndex = 5,
    }, gui)
    bind(fab, "BackgroundColor3", "Raised")
    bind(fab, "TextColor3", "Accent")
    corner(fab, 23)
    local fabStroke = stroke(fab, "Accent", 2)
    FX.addLoop(fabStroke, TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        { Thickness = 4, Transparency = 0.45 }, { Thickness = 2, Transparency = 0 })
    if opts.LogoImage then
        local fimg = create("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Image = opts.LogoImage,
            ScaleType = Enum.ScaleType.Crop,
        }, fab)
        corner(fimg, 23)
    end
    do
        local dragging = false
        local moved = false
        local dragInput = nil
        local dragStart = nil
        local startPos = nil
        fab.InputBegan:Connect(function(input)
            if isPointerInput(input) then
                dragging = true
                moved = false
                dragInput = input
                dragStart = input.Position
                startPos = fab.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        if not moved then
                            FX.shine(fab, 23)
                            window:SetVisible(not window.Shown)
                        end
                    end
                end)
            end
        end)
        connect(UserInputService.InputChanged, function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput) then
                local d = input.Position - dragStart
                if d.Magnitude > 8 then
                    moved = true
                end
                if moved then
                    fab.Position = UDim2.new(
                        startPos.X.Scale, startPos.X.Offset + d.X,
                        startPos.Y.Scale, startPos.Y.Offset + d.Y
                    )
                end
            end
        end)
    end

    function window:SetVisible(v)
        v = v and true or false
        window.Shown = v
        window.VisGen = (window.VisGen or 0) + 1
        local gen = window.VisGen
        if not FX.on() then
            main.Visible = v
            mainScale.Scale = 1
            return
        end
        if v then
            main.Visible = true
            mainScale.Scale = 0.84
            FX.tween(mainScale, FX.pop, { Scale = 1 })
            mainStroke.Color = themeColor("Accent")
            mainStroke.Thickness = 3
            FX.tween(mainStroke, FX.sweep, { Color = themeColor("Stroke"), Thickness = 1 })
        else
            FX.tween(mainScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.9 })
            task.delay(0.17, function()
                if window.VisGen == gen and main.Parent then
                    main.Visible = false
                    mainScale.Scale = 1
                end
            end)
        end
    end

    function window:Toggle()
        window:SetVisible(not window.Shown)
    end

    function window:SetFloatingButton(v)
        fab.Visible = v and true or false
    end

    function window:SetSizeScale(s)
        local cur = viewportSize()
        local w = math.clamp(baseW * s, 330, math.max(cur.X - 8, 330))
        local h = math.clamp(baseH * s, 240, math.max(cur.Y - 8, 240))
        main.Size = UDim2.fromOffset(w, h)
    end

    function window:Relayout()
        local w = main.Size.X.Offset
        if w <= 0 then
            return
        end
        local compact = w < 640
        slash.Visible = not compact
        gameLabel.Visible = not compact
        versionPill.Visible = not compact
        local two = w >= 680
        window.TwoNow = two
        for _, group in ipairs(window.Groups) do
            for _, page in ipairs(group.Pages) do
                if page.Two ~= two then
                    page:SetColumns(two)
                end
            end
        end
    end
    connect(main:GetPropertyChangedSignal("Size"), function()
        window:Relayout()
    end)

    function window:SelectGroup(group)
        self.ActiveGroup = group
        for _, g in ipairs(self.Groups) do
            g.Holder.Visible = (g == group)
            g.Refresh()
        end
        if group.Active and group.Active.Reveal then
            group.Active:Reveal()
        end
    end

    function window:Search(query)
        query = string.lower(query or "")
        local first = nil
        local activeHasHit = false
        for _, card in ipairs(self.Cards) do
            local any = false
            local cardMatch = query ~= "" and string.find(card.TitleLower, query, 1, true) ~= nil
            for _, rec in ipairs(card.Rows) do
                local hit = query == "" or cardMatch or string.find(rec.Name, query, 1, true) ~= nil
                rec.Row.Visible = hit
                if rec.Divider then
                    rec.Divider.Visible = hit
                end
                if hit then
                    any = true
                end
            end
            card.Frame.Visible = any
            if any and query ~= "" then
                first = first or card
                local group = card.Page.Group
                if group == self.ActiveGroup and group.Active == card.Page then
                    activeHasHit = true
                end
            end
        end
        if query ~= "" and first and not activeHasHit then
            self:SelectGroup(first.Page.Group)
            first.Page.Group:SelectPage(first.Page)
        end
    end
    connect(searchBox:GetPropertyChangedSignal("Text"), function()
        window:Search(searchBox.Text)
    end)

    function window:AddTab(titleText, icon)
        local group = { Title = titleText, Pages = {}, Active = nil, Window = window }
        local size = (railW < 60) and 38 or 46
        local btn = create("TextButton", {
            Name = titleText,
            Size = UDim2.fromOffset(size, size),
            Text = icon or "",
            Font = Enum.Font.GothamBold,
            TextSize = 20,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            LayoutOrder = #window.Groups + 1,
        }, rail)
        corner(btn, 12)
        local btnStroke = create("UIStroke", {
            Thickness = 1.5,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, btn)

        local holder = create("Frame", {
            Name = titleText,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Visible = false,
        }, content)
        local head = create("Frame", {
            Size = UDim2.new(1, 0, 0, 52),
            BackgroundTransparency = 1,
        }, holder)
        local heading = label(head, titleText, 24, "Text", Enum.Font.GothamBold)
        heading.Position = UDim2.fromOffset(16, 0)
        heading.Size = UDim2.new(0.5, -16, 1, 0)
        local seg = create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -16, 0.5, 0),
            Size = UDim2.fromOffset(0, 34),
            AutomaticSize = Enum.AutomaticSize.X,
            BorderSizePixel = 0,
            Visible = false,
        }, head)
        bind(seg, "BackgroundColor3", "Surface")
        corner(seg, 17)
        stroke(seg, "Stroke", 1)
        create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 2),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, seg)
        pad(seg, 4, 0, 4, 0)
        local body = create("Frame", {
            Position = UDim2.fromOffset(0, 52),
            Size = UDim2.new(1, 0, 1, -52),
            BackgroundTransparency = 1,
        }, holder)

        group.Holder = holder
        group.Refresh = function()
            local active = (window.ActiveGroup == group)
            btn.BackgroundColor3 = themeColor("Raised")
            btnStroke.Color = themeColor("Accent")
            local goalBg = active and 0 or 1
            local goalText = active and themeColor("Text") or themeColor("SubText")
            if FX.on() and btn.Parent then
                FX.tween(btn, FX.quick, { BackgroundTransparency = goalBg, TextColor3 = goalText })
                FX.tween(btnStroke, FX.quick, { Transparency = goalBg })
            else
                btn.BackgroundTransparency = goalBg
                btn.TextColor3 = goalText
                btnStroke.Transparency = goalBg
            end
        end
        onTheme(group.Refresh)
        btn.MouseButton1Click:Connect(function()
            if FX.on() then
                btn.TextSize = 28
                FX.tween(btn, FX.pop, { TextSize = 20 })
                FX.shine(btn, 12)
            end
            window:SelectGroup(group)
        end)

        function group:SelectPage(page)
            group.Active = page
            for _, p in ipairs(group.Pages) do
                p.Scroll.Visible = (p == page)
                p.Refresh()
            end
            if window.ActiveGroup == group and page.Reveal then
                page:Reveal()
            end
        end

        function group:AddPage(pageName)
            local page = setmetatable({
                Name = pageName,
                Group = group,
                Cards = {},
                Two = window.TwoNow,
            }, Page)
            local scroll = create("ScrollingFrame", {
                Name = pageName,
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Visible = false,
            }, body)
            bind(scroll, "ScrollBarImageColor3", "Accent")
            pad(scroll, 16, 4, 16, 16)
            local cols = create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, scroll)
            create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 12),
                SortOrder = Enum.SortOrder.LayoutOrder,
            }, cols)
            local c1 = create("Frame", {
                Name = "Col1",
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
            }, cols)
            local c2 = create("Frame", {
                Name = "Col2",
                Size = UDim2.new(0.5, -6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Visible = false,
            }, cols)
            for _, c in ipairs({ c1, c2 }) do
                create("UIListLayout", {
                    Padding = UDim.new(0, 12),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }, c)
            end
            page.Scroll = scroll
            page.Cols = { c1, c2 }
            page:SetColumns(window.TwoNow)

            local segBtn = create("TextButton", {
                Name = pageName,
                Size = UDim2.fromOffset(0, 26),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = pageName,
                Font = Enum.Font.GothamMedium,
                TextSize = 13,
                AutoButtonColor = false,
                BorderSizePixel = 0,
                LayoutOrder = #group.Pages + 1,
            }, seg)
            corner(segBtn, 13)
            pad(segBtn, 12, 0, 12, 0)
            page.Refresh = function()
                local active = (group.Active == page)
                segBtn.BackgroundColor3 = themeColor("Raised")
                local goalBg = active and 0 or 1
                local goalText = active and themeColor("Text") or themeColor("SubText")
                if FX.on() and segBtn.Parent then
                    FX.tween(segBtn, FX.quick, { BackgroundTransparency = goalBg, TextColor3 = goalText })
                else
                    segBtn.BackgroundTransparency = goalBg
                    segBtn.TextColor3 = goalText
                end
            end
            onTheme(page.Refresh)
            segBtn.MouseButton1Click:Connect(function()
                FX.shine(segBtn, 13)
                group:SelectPage(page)
            end)

            group.Pages[#group.Pages + 1] = page
            if #group.Pages >= 2 then
                seg.Visible = true
            end
            if not group.Active then
                group:SelectPage(page)
            end
            return page
        end

        window.Groups[#window.Groups + 1] = group
        if not window.ActiveGroup then
            window:SelectGroup(group)
        end
        return group
    end

    connect(UserInputService.InputBegan, function(input, processed)
        if processed then
            return
        end
        if opts.MenuKey and input.KeyCode == opts.MenuKey then
            window:SetVisible(not window.Shown)
        end
    end)
    connect(RunService.Heartbeat, function(dt)
        if not main.Visible then
            return
        end
        local t = os.clock()
        for _, p in ipairs(Library._particles) do
            p.y = p.y + p.dir * p.speed * dt
            if p.y > 1.05 then
                p.y = -0.05
            elseif p.y < -0.05 then
                p.y = 1.05
            end
            local x = p.x + math.sin(t * p.sway + p.phase) * 0.012
            p.inst.Position = UDim2.fromScale(x, p.y)
            if p.spin ~= 0 then
                p.inst.Rotation = (p.inst.Rotation + p.spin * dt) % 360
            end
        end
    end)

    self:_applyFX()
    self:_applyDecor()
    if FX.on() then
        mainScale.Scale = 0.8
        FX.tween(mainScale, FX.pop, { Scale = 1 })
    end
    FX.syncAll()
    return window
end

local TOUCH_ONLY = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local mousemoverel = envFn("mousemoverel")
local mouse1click = envFn("mouse1click")
local mouse1press = envFn("mouse1press")
local mouse1release = envFn("mouse1release")

local DrawingLib = Env.Drawing
local HAS_DRAWING = false
if DrawingLib ~= nil then
    local ok, probe = pcall(function()
        return DrawingLib.new("Line")
    end)
    if ok and probe then
        HAS_DRAWING = true
        pcall(function()
            probe:Remove()
        end)
    end
end

local FS = {
    ok = envFn("writefile") ~= nil and envFn("readfile") ~= nil and envFn("isfolder") ~= nil
        and envFn("makefolder") ~= nil and envFn("listfiles") ~= nil,
}

local Settings = {
    AimEnabled = false,
    AimFOV = 150,
    AimSmooth = 35,
    AimPart = "Head",
    AimActivation = TOUCH_ONLY and "Always" or "Hold RMB",
    AimMethod = "Camera",
    ShowFOV = true,
    WallCheck = true,
    TriggerEnabled = false,
    TriggerDelay = 0,
    TriggerInterval = 120,
    TriggerMethod = TOUCH_ONLY and "Tool Activate" or "Mouse Click",
    TeamCheck = true,
    IncludeNPCs = false,
    ChamsEnabled = false,
    ChamsThroughWalls = true,
    SkeletonEnabled = false,
    HealthEnabled = false,
    TracersEnabled = false,
    TracerOrigin = "Bottom",
    ESPColor = "Red",
    ESPMaxDistance = 1500,
    Weather = "Off",
    WeatherAmount = 120,
    WeatherSpeed = 100,
    WeatherWind = 4,
    WeatherTint = true,
    FlyEnabled = false,
    FlySpeed = 70,
    SpeedEnabled = false,
    SpeedValue = 32,
    SpeedMode = "WalkSpeed",
    InfJump = false,
    Noclip = false,
    Theme = "Velarian",
    WindowSize = 100,
    FloatingButton = true,
    UIAnimations = true,
    WorldTexture = "Off",
    TextureLighting = true,
    TextureParts = true,
    TextureTerrain = true,
    RageEnabled = false,
    RageTarget = "Closest",
    RagePosition = "Back",
    RageDistance = 6,
    RageHeight = 0,
    RageReturn = true,
    RageSpin = true,
    RageSpinSpeed = 1440,
    RageJitter = true,
    RageJitterAmount = 1.2,
    DesyncEnabled = false,
    DesyncDistance = 2,
    DesyncFireInterval = 150,
}
Library.Store = Settings
if not Library.Themes[Settings.Theme] then
    Settings.Theme = "Velarian"
end
Library.ThemeName = Settings.Theme

local State = {
    Entities = {},
    Unloaded = false,
    Warned = {},
    Rem = Vector2.new(0, 0),
    TriggerSince = nil,
    LastShot = 0,
    FOVCircle = nil,
}

local Rage = { Engaged = false }
local Desync = {}

local function getCamera()
    return Workspace.CurrentCamera
end

local function getHumanoid(char)
    if not char then
        return nil
    end
    return char:FindFirstChildOfClass("Humanoid")
end

local function getRoot(char)
    if not char then
        return nil
    end
    local part = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
    if part and part:IsA("BasePart") then
        return part
    end
    return nil
end

local NpcModels = {}

local function trackNpc(inst)
    if inst:IsA("Humanoid") then
        local model = inst.Parent
        if model and model:IsA("Model") then
            NpcModels[model] = inst
        end
    end
end

connect(Workspace.DescendantAdded, trackNpc)
connect(Workspace.DescendantRemoving, function(inst)
    if inst:IsA("Humanoid") and NpcModels[inst.Parent] == inst then
        NpcModels[inst.Parent] = nil
    end
end)
for _, d in ipairs(Workspace:GetDescendants()) do
    trackNpc(d)
end

local function collectEntities()
    local list, n = {}, 0
    local myChar = LocalPlayer.Character
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local hum = getHumanoid(char)
            local root = getRoot(char)
            if hum and root and hum.Health > 0 then
                n = n + 1
                list[n] = { Model = char, Humanoid = hum, Root = root, Name = plr.DisplayName, Player = plr }
            end
        end
    end
    if Settings.IncludeNPCs then
        for model, hum in pairs(NpcModels) do
            if model ~= myChar and model.Parent and hum.Parent == model and hum.Health > 0
                and not Players:GetPlayerFromCharacter(model) then
                local root = getRoot(model)
                if root then
                    n = n + 1
                    list[n] = { Model = model, Humanoid = hum, Root = root, Name = model.Name }
                end
            end
        end
    end
    return list
end

local function isEnemy(e)
    if not Settings.TeamCheck or not e.Player then
        return true
    end
    local mine, theirs = LocalPlayer.Team, e.Player.Team
    if mine ~= nil and theirs ~= nil and mine == theirs then
        return false
    end
    return true
end

local function aimOrigin(cam)
    if TOUCH_ONLY then
        return cam.ViewportSize / 2
    end
    return UserInputService:GetMouseLocation()
end

local sightParams = RaycastParams.new()
sightParams.FilterType = Enum.RaycastFilterType.Exclude
sightParams.IgnoreWater = true
pcall(function()
    sightParams.RespectCanCollide = true
end)

local function hasLineOfSight(cam, entity, part)
    local ignore = { entity.Model }
    if LocalPlayer.Character then
        ignore[2] = LocalPlayer.Character
    end
    sightParams.FilterDescendantsInstances = ignore
    local origin = cam.CFrame.Position
    local result = Workspace:Raycast(origin, part.Position - origin, sightParams)
    return result == nil
end

local function aimPartOf(e)
    local mode = Settings.AimPart
    if mode == "Head" then
        local head = e.Model:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            return head
        end
        return e.Root
    elseif mode == "Torso" then
        local t = e.Model:FindFirstChild("UpperTorso") or e.Model:FindFirstChild("Torso")
        if t and t:IsA("BasePart") then
            return t
        end
        return e.Root
    end
    return e.Root
end

local function aimActive()
    local mode = Settings.AimActivation
    if mode == "Always" then
        return true
    elseif mode == "Hold RMB" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
    elseif mode == "Hold LMB" then
        return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    end
    return false
end

local function pickTarget(cam, origin)
    local bestPart, bestDist = nil, nil
    for _, e in ipairs(State.Entities) do
        if isEnemy(e) then
            local part = aimPartOf(e)
            if part then
                local sp, onScreen = cam:WorldToViewportPoint(part.Position)
                if onScreen then
                    local dist = (Vector2.new(sp.X, sp.Y) - origin).Magnitude
                    if dist <= Settings.AimFOV and (bestDist == nil or dist < bestDist) then
                        if not Settings.WallCheck or hasLineOfSight(cam, e, part) then
                            bestPart, bestDist = part, dist
                        end
                    end
                end
            end
        end
    end
    return bestPart
end

local function stepAimbot(cam, dt)
    local origin = aimOrigin(cam)
    local circle = State.FOVCircle
    if circle then
        circle.Visible = Settings.AimEnabled and Settings.ShowFOV
        circle.Position = origin
        circle.Radius = Settings.AimFOV
    end
    if not Settings.AimEnabled or not aimActive() or UserInputService:GetFocusedTextBox() then
        State.Rem = Vector2.new(0, 0)
        return
    end
    local part = pickTarget(cam, origin)
    if not part then
        State.Rem = Vector2.new(0, 0)
        return
    end
    local s = math.clamp(Settings.AimSmooth, 0, 95) / 100
    local alpha = 1 - s ^ (math.min(dt, 0.1) * 60)
    if Settings.AimMethod == "Mouse" and mousemoverel then
        local sp = cam:WorldToViewportPoint(part.Position)
        local delta = (Vector2.new(sp.X, sp.Y) - origin) * alpha
        local rem = State.Rem + delta
        local ix, fx = math.modf(rem.X)
        local iy, fy = math.modf(rem.Y)
        State.Rem = Vector2.new(fx, fy)
        if ix ~= 0 or iy ~= 0 then
            mousemoverel(ix, iy)
        end
    else
        local goal = CFrame.lookAt(cam.CFrame.Position, part.Position)
        cam.CFrame = cam.CFrame:Lerp(goal, alpha)
    end
end

local triggerParams = RaycastParams.new()
triggerParams.FilterType = Enum.RaycastFilterType.Exclude
triggerParams.IgnoreWater = true
pcall(function()
    triggerParams.RespectCanCollide = true
end)

local function fireOnce()
    local method = Settings.TriggerMethod
    local canClick = mouse1click ~= nil or (mouse1press ~= nil and mouse1release ~= nil)
    if method == "Mouse Click" and not canClick then
        method = "Tool Activate"
        if not State.Warned.NoClick then
            State.Warned.NoClick = true
            Library:Notify("Trigger bot", "No mouse1click, using Tool Activate", 5)
        end
    end
    if method == "Tool Activate" then
        local char = LocalPlayer.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if tool then
            tool:Activate()
        end
    elseif mouse1click then
        mouse1click()
    else
        mouse1press()
        task.delay(0.03, function()
            pcall(mouse1release)
        end)
    end
end

local function stepTrigger(cam, dt)
    if not Settings.TriggerEnabled then
        State.TriggerSince = nil
        return
    end
    if UserInputService:GetFocusedTextBox() then
        return
    end
    local origin = aimOrigin(cam)
    local ray = cam:ViewportPointToRay(origin.X, origin.Y)
    local mine = LocalPlayer.Character
    triggerParams.FilterDescendantsInstances = mine and { mine } or {}
    local hit = Workspace:Raycast(ray.Origin, ray.Direction * 2000, triggerParams)
    local onEnemy = false
    if hit and hit.Instance then
        for _, e in ipairs(State.Entities) do
            if isEnemy(e) and hit.Instance:IsDescendantOf(e.Model) then
                onEnemy = true
                break
            end
        end
    end
    if not onEnemy then
        State.TriggerSince = nil
        return
    end
    local now = os.clock()
    State.TriggerSince = State.TriggerSince or now
    if now - State.TriggerSince >= Settings.TriggerDelay / 1000
        and now - State.LastShot >= Settings.TriggerInterval / 1000 then
        State.LastShot = now
        fireOnce()
    end
end

local ESP_COLORS = {
    Red = Color3.fromRGB(255, 60, 60),
    Green = Color3.fromRGB(70, 255, 110),
    Blue = Color3.fromRGB(70, 140, 255),
    White = Color3.fromRGB(255, 255, 255),
    Yellow = Color3.fromRGB(255, 220, 70),
    Purple = Color3.fromRGB(170, 90, 255),
    Cyan = Color3.fromRGB(70, 230, 230),
    Pink = Color3.fromRGB(255, 110, 190),
    Orange = Color3.fromRGB(255, 150, 50),
}
local ESP_COLOR_ORDER = { "Red", "Green", "Blue", "White", "Yellow", "Purple", "Cyan", "Pink", "Orange" }

local BONES_R15 = {
    { "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
    { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
    { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
    { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
    { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local BONES_R6 = {
    { "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
    { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}
local LINE_KEYS = { "Tracer", "HealthBack", "HealthFill" }

local ESP = { Objects = {}, Chams = {}, Folder = Instance.new("Folder") }
ESP.Folder.Name = "VelarianCh"
ESP.Folder.Parent = GuiParent

local function newDrawing(kind)
    if not HAS_DRAWING then
        return nil
    end
    local ok, obj = pcall(function()
        return DrawingLib.new(kind)
    end)
    if ok then
        return obj
    end
    return nil
end

local function killDrawing(obj)
    if obj then
        pcall(function()
            obj:Remove()
        end)
    end
end

local function lineIn(store, key, thickness, zindex)
    local l = store[key]
    if l == nil then
        l = newDrawing("Line")
        if l then
            l.Visible = false
            l.Transparency = 1
            l.Thickness = thickness
            l.ZIndex = zindex
        end
        store[key] = l or false
    end
    return l or nil
end

local function hideObject(o)
    for _, k in ipairs(LINE_KEYS) do
        if o[k] then
            o[k].Visible = false
        end
    end
    for _, l in pairs(o.Bones) do
        if l then
            l.Visible = false
        end
    end
end

local function destroyObject(o)
    for _, k in ipairs(LINE_KEYS) do
        killDrawing(o[k])
    end
    for _, l in pairs(o.Bones) do
        killDrawing(l)
    end
end

local function updateCham(e, color)
    local h = ESP.Chams[e.Model]
    if not h or not h.Parent then
        h = Instance.new("Highlight")
        h.Name = "VelarianCham"
        h.FillTransparency = 0.55
        h.OutlineTransparency = 0
        h.Adornee = e.Model
        h.Parent = ESP.Folder
        ESP.Chams[e.Model] = h
    end
    h.FillColor = color
    h.OutlineColor = color
    h.DepthMode = Settings.ChamsThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop
        or Enum.HighlightDepthMode.Occluded
    h.Enabled = true
end

local function drawEntity(cam, e, o, color, vp)
    local rootSp = cam:WorldToViewportPoint(e.Root.Position)
    local inFront = rootSp.Z > 0

    if Settings.TracersEnabled then
        local line = lineIn(o, "Tracer", 1, 1)
        if line then
            if inFront then
                local from
                if Settings.TracerOrigin == "Center" then
                    from = vp / 2
                elseif Settings.TracerOrigin == "Mouse" then
                    from = UserInputService:GetMouseLocation()
                else
                    from = Vector2.new(vp.X / 2, vp.Y)
                end
                line.From = from
                line.To = Vector2.new(rootSp.X, rootSp.Y)
                line.Color = color
                line.Visible = true
            else
                line.Visible = false
            end
        end
    elseif o.Tracer then
        o.Tracer.Visible = false
    end

    if Settings.HealthEnabled then
        local back = lineIn(o, "HealthBack", 4, 1)
        local fill = lineIn(o, "HealthFill", 2, 2)
        if back and fill then
            local cf, size = e.Model:GetBoundingBox()
            local topSp = cam:WorldToViewportPoint(cf.Position + Vector3.new(0, size.Y / 2, 0))
            local botSp = cam:WorldToViewportPoint(cf.Position - Vector3.new(0, size.Y / 2, 0))
            if topSp.Z > 0 and botSp.Z > 0 then
                local height = botSp.Y - topSp.Y
                local x = rootSp.X - height * 0.3 - 6
                local ratio = math.clamp(e.Humanoid.Health / math.max(e.Humanoid.MaxHealth, 1), 0, 1)
                back.From = Vector2.new(x, botSp.Y + 1)
                back.To = Vector2.new(x, topSp.Y - 1)
                back.Color = Color3.new(0, 0, 0)
                back.Visible = true
                fill.From = Vector2.new(x, botSp.Y)
                fill.To = Vector2.new(x, botSp.Y - height * ratio)
                fill.Color = Color3.fromRGB(255, 60, 60):Lerp(Color3.fromRGB(80, 255, 110), ratio)
                fill.Visible = true
            else
                back.Visible = false
                fill.Visible = false
            end
        end
    else
        if o.HealthBack then
            o.HealthBack.Visible = false
        end
        if o.HealthFill then
            o.HealthFill.Visible = false
        end
    end

    for _, l in pairs(o.Bones) do
        if l then
            l.Visible = false
        end
    end
    if Settings.SkeletonEnabled then
        local set = nil
        if e.Model:FindFirstChild("UpperTorso") then
            set = BONES_R15
        elseif e.Model:FindFirstChild("Torso") then
            set = BONES_R6
        end
        if set then
            for i, pair in ipairs(set) do
                local a = e.Model:FindFirstChild(pair[1])
                local b = e.Model:FindFirstChild(pair[2])
                if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                    local line = lineIn(o.Bones, i, 1, 1)
                    if line then
                        local sa = cam:WorldToViewportPoint(a.Position)
                        local sb = cam:WorldToViewportPoint(b.Position)
                        if sa.Z > 0 and sb.Z > 0 then
                            line.From = Vector2.new(sa.X, sa.Y)
                            line.To = Vector2.new(sb.X, sb.Y)
                            line.Color = color
                            line.Visible = true
                        end
                    end
                end
            end
        end
    end
end

local function stepESP(cam)
    local color = ESP_COLORS[Settings.ESPColor] or ESP_COLORS.Red
    local camPos = cam.CFrame.Position
    local vp = cam.ViewportSize
    local drawingsWanted = HAS_DRAWING
        and (Settings.SkeletonEnabled or Settings.HealthEnabled or Settings.TracersEnabled)
    local seenAny, seenCham = {}, {}
    for _, e in ipairs(State.Entities) do
        seenAny[e.Model] = true
        local show = isEnemy(e) and (e.Root.Position - camPos).Magnitude <= Settings.ESPMaxDistance
        if show and Settings.ChamsEnabled then
            seenCham[e.Model] = true
            updateCham(e, color)
        end
        local o = ESP.Objects[e.Model]
        if show and drawingsWanted then
            if not o then
                o = { Bones = {} }
                ESP.Objects[e.Model] = o
            end
            drawEntity(cam, e, o, color, vp)
        elseif o then
            hideObject(o)
        end
    end
    for model, h in pairs(ESP.Chams) do
        if not seenCham[model] then
            h:Destroy()
            ESP.Chams[model] = nil
        end
    end
    for model, o in pairs(ESP.Objects) do
        if not seenAny[model] then
            destroyObject(o)
            ESP.Objects[model] = nil
        end
    end
end

if HAS_DRAWING then
    local circle = newDrawing("Circle")
    if circle then
        circle.Visible = false
        circle.Filled = false
        circle.Thickness = 1
        circle.NumSides = 64
        circle.Color = Color3.fromRGB(255, 255, 255)
        circle.Transparency = 1
        State.FOVCircle = circle
    end
end

local Controls = { Obj = nil, NextTry = 0 }

local function getMoveVector(hum, cam)
    if not Controls.Obj and os.clock() >= Controls.NextTry then
        Controls.NextTry = os.clock() + 2
        local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
        local module = scripts and scripts:FindFirstChild("PlayerModule")
        if module then
            local ok, result = pcall(function()
                return require(module):GetControls()
            end)
            if ok and result and type(result.GetMoveVector) == "function" then
                Controls.Obj = result
            end
        end
    end
    if Controls.Obj then
        local ok, v = pcall(function()
            return Controls.Obj:GetMoveVector()
        end)
        if ok and typeof(v) == "Vector3" then
            return v
        end
    end
    local rel = cam.CFrame:VectorToObjectSpace(hum.MoveDirection)
    return Vector3.new(rel.X, 0, rel.Z)
end

local Fly = { Active = false, BV = nil, BG = nil, PadUp = false, PadDown = false }
local flyPad = nil

local function stopFly()
    if Fly.BV then
        Fly.BV:Destroy()
        Fly.BV = nil
    end
    if Fly.BG then
        Fly.BG:Destroy()
        Fly.BG = nil
    end
    if Fly.Active then
        Fly.Active = false
        local hum = getHumanoid(LocalPlayer.Character)
        if hum then
            hum.PlatformStand = false
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end
end

local function stepFly(dt)
    local char = LocalPlayer.Character
    local hum, root, cam = getHumanoid(char), getRoot(char), getCamera()
    if flyPad then
        flyPad.Visible = (Settings.FlyEnabled and UserInputService.TouchEnabled) and true or false
    end
    local wanted = Settings.FlyEnabled and hum and root and cam and hum.Health > 0 and not Rage.Engaged
    if not wanted then
        if Fly.Active then
            stopFly()
        end
        return
    end
    if not Fly.BV or Fly.BV.Parent ~= root then
        if Fly.BV then
            Fly.BV:Destroy()
        end
        if Fly.BG then
            Fly.BG:Destroy()
        end
        Fly.BV = Instance.new("BodyVelocity")
        Fly.BV.MaxForce = Vector3.new(1e9, 1e9, 1e9)
        Fly.BV.Velocity = Vector3.new(0, 0, 0)
        Fly.BV.Parent = root
        Fly.BG = Instance.new("BodyGyro")
        Fly.BG.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
        Fly.BG.P = 20000
        Fly.BG.D = 500
        Fly.BG.CFrame = cam.CFrame
        Fly.BG.Parent = root
        Fly.Active = true
    end
    hum.PlatformStand = true
    local mv = getMoveVector(hum, cam)
    local dir = cam.CFrame.RightVector * mv.X + cam.CFrame.LookVector * (-mv.Z)
    local typing = UserInputService:GetFocusedTextBox() ~= nil
    if Fly.PadUp or (not typing and UserInputService:IsKeyDown(Enum.KeyCode.Space)) then
        dir = dir + Vector3.new(0, 1, 0)
    end
    if Fly.PadDown or (not typing and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)) then
        dir = dir - Vector3.new(0, 1, 0)
    end
    if dir.Magnitude > 1 then
        dir = dir.Unit
    end
    Fly.BV.Velocity = dir * Settings.FlySpeed
    Fly.BG.CFrame = cam.CFrame
end

local SpeedState = { Hum = nil, Orig = nil }

local function restoreSpeed()
    if SpeedState.Hum and SpeedState.Hum.Parent and SpeedState.Orig then
        SpeedState.Hum.WalkSpeed = SpeedState.Orig
    end
    SpeedState.Hum = nil
    SpeedState.Orig = nil
end

local function stepSpeed(dt)
    local char = LocalPlayer.Character
    local hum, root = getHumanoid(char), getRoot(char)
    if not (Settings.SpeedEnabled and hum and root and hum.Health > 0) then
        restoreSpeed()
        return
    end
    if Settings.SpeedMode == "WalkSpeed" then
        if SpeedState.Hum ~= hum then
            restoreSpeed()
            SpeedState.Hum = hum
            SpeedState.Orig = hum.WalkSpeed
        end
        if hum.WalkSpeed ~= Settings.SpeedValue then
            hum.WalkSpeed = Settings.SpeedValue
        end
    else
        restoreSpeed()
        if not Fly.Active and not Rage.Engaged then
            local extra = math.max(Settings.SpeedValue - hum.WalkSpeed, 0)
            local md = hum.MoveDirection
            if extra > 0 and md.Magnitude > 0 then
                root.CFrame = root.CFrame + md * (extra * dt)
            end
        end
    end
end

local NoclipChanged = {}

local function restoreNoclip()
    for part in pairs(NoclipChanged) do
        if part.Parent then
            part.CanCollide = true
        end
    end
    NoclipChanged = {}
end

local function stepNoclip()
    local char = LocalPlayer.Character
    if Settings.Noclip and char then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and p.CanCollide then
                NoclipChanged[p] = true
                p.CanCollide = false
            end
        end
    elseif next(NoclipChanged) ~= nil then
        restoreNoclip()
    end
end

connect(UserInputService.JumpRequest, function()
    if Settings.InfJump then
        local hum = getHumanoid(LocalPlayer.Character)
        if hum and hum.Health > 0 then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end
end)

do
    local ZERO = Vector3.new(0, 0, 0)
    local EYE_HEIGHT = 1.5
    local REPICK_EVERY = 0.5
    local rnd = Random.new()
    local run = { Active = false, Saved = nil, TargetModel = nil, NextPick = 0, Angle = 0, Pivot = nil, Base = nil }

    local function finite(v)
        return v.X == v.X and v.Y == v.Y and v.Z == v.Z
            and math.abs(v.X) < 1e5 and math.abs(v.Y) < 1e5 and math.abs(v.Z) < 1e5
    end

    local function flatten(v)
        local f = Vector3.new(v.X, 0, v.Z)
        if f.Magnitude < 1e-3 then
            return nil
        end
        return f.Unit
    end

    -- World space, Y up. Head/Down: Distance is vertical. Front/Back: Distance is horizontal along the
    -- enemy's facing. Middle: inside the body, Distance ignored. Height is added on top for every mode.
    function Rage.position(mode, rootPos, rootLook, headPos, distance, height)
        local forward = flatten(rootLook) or Vector3.new(0, 0, -1)
        local base, dir = rootPos, ZERO
        if mode == "Head" then
            base, dir = headPos, Vector3.new(0, 1, 0)
        elseif mode == "Down" then
            dir = Vector3.new(0, -1, 0)
        elseif mode == "Front" then
            dir = forward
        elseif mode == "Back" then
            dir = -forward
        end
        return base + dir * distance + Vector3.new(0, height, 0)
    end

    local function findEntity(model)
        if not model then
            return nil
        end
        for _, e in ipairs(State.Entities) do
            if e.Model == model then
                return e
            end
        end
        return nil
    end

    local function pickBest(rootPos, cam)
        local mode = Settings.RageTarget
        local center = cam.ViewportSize / 2
        local best, bestScore = nil, nil
        for _, e in ipairs(State.Entities) do
            if isEnemy(e) then
                local score
                if mode == "Lowest Health" then
                    score = e.Humanoid.Health
                elseif mode == "Crosshair" then
                    local sp, onScreen = cam:WorldToViewportPoint(e.Root.Position)
                    if onScreen then
                        score = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    else
                        score = 1e6 + (e.Root.Position - rootPos).Magnitude
                    end
                else
                    score = (e.Root.Position - rootPos).Magnitude
                end
                if bestScore == nil or score < bestScore then
                    best, bestScore = e, score
                end
            end
        end
        return best
    end

    local function disengage()
        if Rage.Engaged then
            Rage.Engaged = false
            local saved = run.Saved
            local cam = getCamera()
            if saved and saved.Hum.Parent then
                if cam and run.Pivot and cam.CameraSubject == run.Pivot then
                    cam.CameraSubject = saved.Hum
                end
                saved.Hum.AutoRotate = saved.AutoRotate
            end
        end
        if run.Pivot then
            run.Pivot:Destroy()
            run.Pivot = nil
        end
        run.Base = nil
    end

    function Rage.stop(doReturn)
        local saved = run.Saved
        disengage()
        if doReturn and saved and saved.Root.Parent and saved.Hum.Parent and saved.Hum.Health > 0 then
            pcall(function()
                saved.Root.AssemblyLinearVelocity = ZERO
                saved.Root.AssemblyAngularVelocity = ZERO
                saved.Root.CFrame = saved.CFrame
            end)
        end
        run.Saved = nil
        run.Active = false
        run.TargetModel = nil
    end

    function Rage.step(dt)
        local char = LocalPlayer.Character
        local hum, root = getHumanoid(char), getRoot(char)
        local alive = hum ~= nil and root ~= nil and hum.Health > 0
        if not (Settings.RageEnabled and alive) then
            if run.Active then
                Rage.stop((not Settings.RageEnabled) and alive and Settings.RageReturn)
            end
            return
        end
        if run.Active and run.Saved.Root ~= root then
            Rage.stop(false)
        end
        if not run.Active then
            run.Saved = { Root = root, Hum = hum, CFrame = root.CFrame, AutoRotate = hum.AutoRotate }
            run.Active = true
            run.Angle = 0
            run.NextPick = 0
        end
        local cam = getCamera()
        if not cam then
            return
        end
        local now = os.clock()
        local entity = findEntity(run.TargetModel)
        if not entity or now >= run.NextPick then
            run.NextPick = now + REPICK_EVERY
            local best = pickBest(root.Position, cam)
            if best then
                entity = best
                run.TargetModel = best.Model
            end
        end
        if not entity then
            disengage()
            return
        end
        local tRoot = entity.Root
        local head = entity.Model:FindFirstChild("Head")
        local headPos = (head and head:IsA("BasePart")) and head.Position or (tRoot.Position + Vector3.new(0, 2, 0))
        local pos = Rage.position(Settings.RagePosition, tRoot.Position, tRoot.CFrame.LookVector, headPos,
            Settings.RageDistance, Settings.RageHeight)
        if not finite(pos) then
            disengage()
            return
        end
        if not Rage.Engaged then
            Rage.Engaged = true
            hum.AutoRotate = false
        end
        local face = flatten(tRoot.Position - pos) or flatten(tRoot.CFrame.LookVector) or Vector3.new(0, 0, -1)
        local cf = CFrame.lookAt(pos, pos + face)
        run.Base = pos
        if Settings.RageSpin then
            run.Angle = (run.Angle + Settings.RageSpinSpeed * dt) % 360
            cf = cf * CFrame.Angles(0, math.rad(run.Angle), 0)
        end
        if Settings.RageJitter then
            local j = Settings.RageJitterAmount
            cf = cf + Vector3.new(rnd:NextNumber(-j, j), rnd:NextNumber(-j, j) * 0.5, rnd:NextNumber(-j, j))
        end
        root.CFrame = cf
        root.AssemblyLinearVelocity = ZERO
        root.AssemblyAngularVelocity = ZERO
    end

    -- Runs before the camera script so the camera follows the stable position, not the jittering root.
    function Rage.stepCamera()
        if not Rage.Engaged or not run.Base then
            return
        end
        local cam = getCamera()
        if not cam then
            return
        end
        local pivot = run.Pivot
        if not pivot or not pivot.Parent then
            pivot = Instance.new("Part")
            pivot.Name = "VelarianPivot"
            pivot.Anchored = true
            pivot.CanCollide = false
            pivot.CanQuery = false
            pivot.CanTouch = false
            pivot.Transparency = 1
            pivot.Size = Vector3.new(0.2, 0.2, 0.2)
            pivot.Parent = cam
            run.Pivot = pivot
        end
        pivot.CFrame = CFrame.new(run.Base + Vector3.new(0, EYE_HEIGHT, 0))
        if cam.CameraSubject ~= pivot then
            cam.CameraSubject = pivot
        end
    end

    function Rage.status()
        return "active=" .. tostring(run.Active) .. " engaged=" .. tostring(Rage.Engaged)
    end
end

do
    local run = { Root = nil, Decoy = nil, DecoyRoot = nil, RealParts = {}, ChildConn = nil, TargetModel = nil, NextPick = 0, FireAt = 0 }

    local function flatten(v)
        local f = Vector3.new(v.X, 0, v.Z)
        if f.Magnitude < 1e-3 then
            return nil
        end
        return f.Unit
    end

    local function hideReal(char)
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                run.RealParts[part] = true
                part.LocalTransparencyModifier = 1
            end
        end
        run.ChildConn = char.DescendantAdded:Connect(function(inst)
            if run.Root and inst:IsA("BasePart") then
                run.RealParts[inst] = true
                inst.LocalTransparencyModifier = 1
            end
        end)
    end

    local function showReal()
        for part in pairs(run.RealParts) do
            if part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = 0
                end)
            end
        end
        run.RealParts = {}
        if run.ChildConn then
            run.ChildConn:Disconnect()
            run.ChildConn = nil
        end
    end

    -- Visual-only: a script-created clone parented under our own ESP folder never replicates to the
    -- server or other clients, so only we see this frozen stand-in.
    local function buildDecoy(char)
        local clone = char:Clone()
        clone.Name = "VelarianDesyncDecoy"
        for _, s in ipairs(clone:GetDescendants()) do
            if s:IsA("Script") or s:IsA("LocalScript") or s:IsA("ModuleScript") then
                s:Destroy()
            end
        end
        local live = {}
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                live[part.Name] = part
            end
        end
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") then
                local src = live[part.Name]
                if src then
                    part.CFrame = src.CFrame
                end
                part.Anchored = true
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
                part.Massless = true
            end
        end
        local hum = clone:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.PlatformStand = true
            hum.WalkSpeed = 0
            hum.JumpPower = 0
        end
        clone.Parent = ESP.Folder
        return clone
    end

    local function pickClosest(rootPos)
        local best, bestDist = nil, nil
        for _, e in ipairs(State.Entities) do
            if isEnemy(e) then
                local d = (e.Root.Position - rootPos).Magnitude
                if bestDist == nil or d < bestDist then
                    best, bestDist = e, d
                end
            end
        end
        return best
    end

    local function findTarget(model)
        if not model then
            return nil
        end
        for _, e in ipairs(State.Entities) do
            if e.Model == model then
                return e
            end
        end
        return nil
    end

    local function start(char, root)
        run.Decoy = buildDecoy(char)
        run.DecoyRoot = run.Decoy:FindFirstChild("HumanoidRootPart") or run.Decoy.PrimaryPart
        hideReal(char)
        local cam = getCamera()
        if cam and run.DecoyRoot then
            cam.CameraSubject = run.DecoyRoot
        end
        run.Root = root
        run.NextPick = 0
        run.FireAt = 0
    end

    function Desync.stop()
        if not run.Root then
            return
        end
        local char = LocalPlayer.Character
        local hum = getHumanoid(char)
        local cam = getCamera()
        if cam and hum and hum.Parent then
            cam.CameraSubject = hum
        end
        showReal()
        if run.Decoy then
            run.Decoy:Destroy()
            run.Decoy = nil
        end
        run.DecoyRoot = nil
        run.Root = nil
        run.TargetModel = nil
    end

    function Desync.step(dt)
        local char = LocalPlayer.Character
        local hum, root = getHumanoid(char), getRoot(char)
        local alive = hum ~= nil and root ~= nil and hum.Health > 0
        if run.Root and run.Root ~= root then
            Desync.stop()
        end
        local wanted = Settings.DesyncEnabled and alive
        if wanted and not run.Root then
            start(char, root)
        elseif not wanted and run.Root then
            Desync.stop()
            return
        end
        if not run.Root then
            return
        end
        local now = os.clock()
        local entity = findTarget(run.TargetModel)
        if not entity or now >= run.NextPick then
            run.NextPick = now + 0.5
            local best = pickClosest(root.Position)
            if best then
                entity = best
                run.TargetModel = best.Model
            end
        end
        if not entity then
            return
        end
        local tRoot = entity.Root
        local head = entity.Model:FindFirstChild("Head")
        local headPos = (head and head:IsA("BasePart")) and head.Position or (tRoot.Position + Vector3.new(0, 2, 0))
        local faceDir = flatten(tRoot.CFrame.LookVector) or Vector3.new(0, 0, -1)
        local pos = headPos - faceDir * Settings.DesyncDistance
        local cf = CFrame.lookAt(pos, headPos)
        root.CFrame = cf
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
        if now >= run.FireAt then
            run.FireAt = now + Settings.DesyncFireInterval / 1000
            fireOnce()
        end
    end

    function Desync.status()
        return "active=" .. tostring(run.Root ~= nil)
    end
end

local function cleanName(s)
    s = tostring(s or ""):gsub("[^%w%-_ ]", "")
    s = s:match("^%s*(.-)%s*$")
    return s:sub(1, 40)
end

local function ensureFolder()
    if not Env.isfolder(CONFIG.ConfigFolder) then
        Env.makefolder(CONFIG.ConfigFolder)
    end
end

local function listConfigs()
    local names = {}
    if not FS.ok then
        return names
    end
    local ok, files = pcall(function()
        ensureFolder()
        return Env.listfiles(CONFIG.ConfigFolder)
    end)
    if ok and type(files) == "table" then
        for _, path in ipairs(files) do
            local name = tostring(path):match("([^/\\]+)%.json$")
            if name then
                names[#names + 1] = name
            end
        end
        table.sort(names)
    end
    return names
end

local function saveConfig(name)
    name = cleanName(name)
    if name == "" then
        return false, "Type a config name first."
    end
    if not FS.ok then
        return false, "This executor has no file functions."
    end
    local snapshot = {}
    for k, v in pairs(Settings) do
        local t = type(v)
        if t == "number" or t == "string" or t == "boolean" then
            snapshot[k] = v
        end
    end
    local ok, err = pcall(function()
        ensureFolder()
        Env.writefile(CONFIG.ConfigFolder .. "/" .. name .. ".json", HttpService:JSONEncode(snapshot))
    end)
    if not ok then
        return false, tostring(err)
    end
    return true, name
end

local function loadConfig(name)
    name = cleanName(name)
    if name == "" then
        return false, "Pick a saved config first."
    end
    if not FS.ok then
        return false, "This executor has no file functions."
    end
    local ok, data = pcall(function()
        return HttpService:JSONDecode(Env.readfile(CONFIG.ConfigFolder .. "/" .. name .. ".json"))
    end)
    if not ok or type(data) ~= "table" then
        return false, "Could not read that config."
    end
    local applied = 0
    for key, value in pairs(data) do
        local element = Library.Elements[key]
        if element and type(value) == type(Settings[key]) then
            element:Set(value)
            applied = applied + 1
        end
    end
    return true, name .. " (" .. applied .. " values)"
end

local function deleteConfig(name)
    name = cleanName(name)
    if name == "" then
        return false, "Pick a saved config first."
    end
    local del = envFn("delfile")
    if not FS.ok or not del then
        return false, "This executor has no delfile."
    end
    local ok, err = pcall(function()
        del(CONFIG.ConfigFolder .. "/" .. name .. ".json")
    end)
    if not ok then
        return false, tostring(err)
    end
    return true, name
end

local WEATHER_ORDER = { "Off", "Snow", "Rain", "Winter", "Fall", "Blossom Fall", "Pizza Rain" }

local NEUTRAL_TINT = { color = Color3.new(1, 1, 1), saturation = 0, brightness = 0, contrast = 0 }

local WEATHER = {
    Snow = {
        shape = "dot",
        colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(226, 238, 255) },
        size = { 0.07, 0.15 },
        fall = { 4, 8 },
        sway = 1.2,
        alpha = { 0.05, 0.35 },
        density = 1,
        tint = { color = Color3.fromRGB(228, 236, 255), saturation = -0.05, brightness = 0, contrast = 0.03 },
    },
    Rain = {
        shape = "streak",
        colors = { Color3.fromRGB(170, 198, 240), Color3.fromRGB(200, 218, 250) },
        size = { 0.03, 0.045 },
        length = { 1.2, 2.0 },
        fall = { 55, 75 },
        sway = 0,
        alpha = { 0.4, 0.7 },
        density = 1.5,
        tint = { color = Color3.fromRGB(196, 208, 228), saturation = -0.2, brightness = -0.05, contrast = 0.04 },
    },
    Winter = {
        shape = "dot",
        colors = { Color3.fromRGB(255, 255, 255), Color3.fromRGB(214, 232, 255) },
        size = { 0.08, 0.18 },
        fall = { 3, 6 },
        sway = 1.6,
        alpha = { 0.05, 0.3 },
        density = 1.4,
        tint = { color = Color3.fromRGB(190, 218, 255), saturation = -0.18, brightness = 0.03, contrast = 0.06 },
    },
    Fall = {
        shape = "glyph",
        glyphs = { "🍂", "🍁" },
        size = { 0.45, 0.8 },
        fall = { 2.5, 5 },
        sway = 2.4,
        spin = { -120, 120 },
        alpha = { 0, 0.1 },
        density = 0.6,
        tint = { color = Color3.fromRGB(255, 214, 168), saturation = 0.18, brightness = 0, contrast = 0.05 },
    },
    ["Blossom Fall"] = {
        shape = "glyph",
        glyphs = { "🌸" },
        size = { 0.35, 0.65 },
        fall = { 2, 4.5 },
        sway = 2,
        spin = { -90, 90 },
        alpha = { 0, 0.1 },
        density = 0.8,
        tint = { color = Color3.fromRGB(255, 226, 238), saturation = 0.12, brightness = 0.02, contrast = 0.02 },
    },
    ["Pizza Rain"] = {
        shape = "glyph",
        glyphs = { "🍕" },
        size = { 0.9, 1.5 },
        fall = { 12, 22 },
        sway = 0.4,
        spin = { -180, 180 },
        alpha = { 0, 0 },
        density = 0.35,
        tint = nil,
    },
}

local WEATHER_BOX = { Radius = 30, Down = 8, Up = 28 }
local WEATHER_MAX = 360
local WIND_DIR = Vector3.new(0.89, 0, 0.45)

local Weather = {
    Name = "Off",
    Preset = nil,
    Pool = {},
    Shown = 0,
    Folder = Instance.new("Folder"),
    Tint = nil,
    Rnd = Random.new(),
}
Weather.Folder.Name = "VelarianWeather"
Weather.Folder.Parent = GuiParent

local function weatherClear()
    for _, p in ipairs(Weather.Pool) do
        pcall(function()
            p.gui:Destroy()
        end)
        pcall(function()
            p.att:Destroy()
        end)
    end
    Weather.Pool = {}
    Weather.Shown = 0
end

local function weatherTint()
    local preset = Weather.Preset
    local want = NEUTRAL_TINT
    if preset and preset.tint and Settings.WeatherTint then
        want = preset.tint
    end
    if not Weather.Tint then
        if want == NEUTRAL_TINT then
            return
        end
        local cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "VelarianTint"
        cc.Parent = Lighting
        Weather.Tint = cc
    end
    TweenService:Create(Weather.Tint, TweenInfo.new(0.8), {
        TintColor = want.color,
        Saturation = want.saturation,
        Brightness = want.brightness,
        Contrast = want.contrast,
    }):Play()
end

local function weatherMake(preset)
    local r = Weather.Rnd
    local att = Instance.new("Attachment")
    att.Parent = Workspace.Terrain

    local w = r:NextNumber(preset.size[1], preset.size[2])
    local h = w
    if preset.length then
        h = r:NextNumber(preset.length[1], preset.length[2])
    end

    local gui = Instance.new("BillboardGui")
    gui.Adornee = att
    gui.AlwaysOnTop = false
    gui.LightInfluence = 0
    gui.ResetOnSpawn = false
    gui.Active = false
    gui.MaxDistance = WEATHER_BOX.Radius * 2
    gui.Size = UDim2.fromScale(w, h)

    local inner
    if preset.shape == "glyph" then
        inner = Instance.new("TextLabel")
        inner.BackgroundTransparency = 1
        inner.Size = UDim2.fromScale(1, 1)
        inner.Text = preset.glyphs[r:NextInteger(1, #preset.glyphs)]
        inner.TextScaled = true
        inner.Font = Enum.Font.SourceSans
        inner.TextColor3 = Color3.new(1, 1, 1)
        inner.TextTransparency = r:NextNumber(preset.alpha[1], preset.alpha[2])
    else
        inner = Instance.new("Frame")
        inner.BorderSizePixel = 0
        inner.Size = UDim2.fromScale(1, 1)
        inner.BackgroundColor3 = preset.colors[r:NextInteger(1, #preset.colors)]
        inner.BackgroundTransparency = r:NextNumber(preset.alpha[1], preset.alpha[2])
        if preset.shape == "dot" then
            local round = Instance.new("UICorner")
            round.CornerRadius = UDim.new(1, 0)
            round.Parent = inner
        end
    end
    inner.Parent = gui
    gui.Parent = Weather.Folder

    local spin = 0
    if preset.spin then
        spin = r:NextNumber(preset.spin[1], preset.spin[2])
    end
    return {
        att = att,
        gui = gui,
        inner = inner,
        pos = nil,
        fall = r:NextNumber(preset.fall[1], preset.fall[2]),
        sway = preset.sway * r:NextNumber(0.6, 1.4),
        freq = r:NextNumber(0.7, 1.6),
        phase = r:NextNumber(0, 6.2832),
        spin = spin,
        rot = r:NextNumber(0, 360),
    }
end

local function weatherSet(name)
    Weather.Name = name
    Weather.Preset = WEATHER[name]
    weatherClear()
    weatherTint()
end

local function stepWeather(cam, dt)
    local preset = Weather.Preset
    if not preset then
        return
    end
    local want = math.min(WEATHER_MAX, math.floor(Settings.WeatherAmount * preset.density))
    local pool = Weather.Pool
    local built = 0
    while #pool < want and built < 30 do
        pool[#pool + 1] = weatherMake(preset)
        built = built + 1
    end
    local active = math.min(#pool, want)
    if Weather.Shown ~= active then
        for i = 1, #pool do
            pool[i].gui.Enabled = i <= active
        end
        Weather.Shown = active
    end

    local camPos = cam.CFrame.Position
    local speed = Settings.WeatherSpeed / 100
    local wind = WIND_DIR * Settings.WeatherWind
    local t = os.clock()
    local radius, down, up = WEATHER_BOX.Radius, WEATHER_BOX.Down, WEATHER_BOX.Up
    local span = radius * 2
    local rnd = Weather.Rnd
    for i = 1, active do
        local p = pool[i]
        local pos = p.pos
        if not pos then
            pos = Vector3.new(
                camPos.X + rnd:NextNumber(-radius, radius),
                camPos.Y + rnd:NextNumber(-down, up),
                camPos.Z + rnd:NextNumber(-radius, radius)
            )
        else
            local sx = math.sin(t * p.freq + p.phase) * p.sway
            local sz = math.cos(t * p.freq * 0.8 + p.phase) * p.sway
            pos = pos + Vector3.new(wind.X + sx, -p.fall * speed, wind.Z + sz) * dt
        end
        local rx = (pos.X - camPos.X + radius) % span - radius
        local rz = (pos.Z - camPos.Z + radius) % span - radius
        local ry = pos.Y - camPos.Y
        if ry < -down or ry > up then
            rx = rnd:NextNumber(-radius, radius)
            rz = rnd:NextNumber(-radius, radius)
            ry = up - rnd:NextNumber(0, 4)
        end
        pos = Vector3.new(camPos.X + rx, camPos.Y + ry, camPos.Z + rz)
        p.pos = pos
        p.att.WorldPosition = pos
        if p.spin ~= 0 then
            p.inner.Rotation = (p.rot + t * p.spin) % 360
        end
    end
end

local function weatherDestroy()
    weatherClear()
    pcall(function()
        Weather.Folder:Destroy()
    end)
    if Weather.Tint then
        pcall(function()
            Weather.Tint:Destroy()
        end)
        Weather.Tint = nil
    end
end

local Tex = {
    Name = "Off",
    Order = { "Off", "Bloomy Mood", "Cherry Blossom", "Pizza", "Fall", "Winter", "Hacker" },
}

do
    local function rgb(r, g, b)
        return Color3.fromRGB(r, g, b)
    end

    local THEMES = {
        ["Bloomy Mood"] = {
            light = {
                ClockTime = 14.5, Brightness = 1.2, ExposureCompensation = -0.4,
                Ambient = rgb(92, 98, 108), OutdoorAmbient = rgb(108, 114, 124),
                ColorShift_Top = rgb(70, 74, 82), ColorShift_Bottom = rgb(40, 42, 48),
                FogColor = rgb(130, 136, 146), FogStart = 40, FogEnd = 380,
            },
            atmosphere = { Density = 0.62, Offset = 0.08, Color = rgb(138, 146, 158), Decay = rgb(96, 104, 116), Glare = 0, Haze = 3.2 },
            clouds = { Cover = 1, Density = 0.92, Color = rgb(96, 102, 112) },
            correction = { Saturation = -0.38, Contrast = 0.12, Brightness = -0.04, TintColor = rgb(208, 214, 226) },
            bloom = { Intensity = 0.7, Size = 28, Threshold = 0.85 },
            sky = { StarCount = 0, CelestialBodiesShown = false },
            parts = { colors = { rgb(120, 126, 136), rgb(98, 104, 114), rgb(140, 146, 156), rgb(76, 82, 92) } },
            terrain = { ground = rgb(104, 110, 118), rock = rgb(88, 94, 102), sand = rgb(130, 136, 144), ice = rgb(170, 176, 186) },
        },
        ["Cherry Blossom"] = {
            light = {
                ClockTime = 16, Brightness = 2.6, ExposureCompensation = 0.1,
                Ambient = rgb(255, 214, 228), OutdoorAmbient = rgb(255, 226, 236),
                ColorShift_Top = rgb(255, 200, 222), ColorShift_Bottom = rgb(120, 80, 100),
                FogColor = rgb(255, 220, 232), FogStart = 60, FogEnd = 500,
            },
            atmosphere = { Density = 0.38, Offset = 0.2, Color = rgb(255, 208, 226), Decay = rgb(255, 170, 200), Glare = 0.6, Haze = 1.4 },
            clouds = { Cover = 0.45, Density = 0.5, Color = rgb(255, 236, 244) },
            correction = { Saturation = 0.12, Contrast = 0.04, Brightness = 0.04, TintColor = rgb(255, 226, 238) },
            bloom = { Intensity = 0.45, Size = 22, Threshold = 0.95 },
            sunrays = { Intensity = 0.12, Spread = 0.6 },
            sky = { StarCount = 0, CelestialBodiesShown = true },
            parts = { colors = { rgb(255, 183, 206), rgb(255, 230, 238), rgb(255, 248, 250), rgb(246, 150, 186) } },
            terrain = { ground = rgb(255, 205, 222), rock = rgb(240, 225, 232), sand = rgb(255, 236, 240), ice = rgb(255, 250, 252) },
        },
        ["Pizza"] = {
            light = {
                ClockTime = 17, Brightness = 2.3, ExposureCompensation = 0,
                Ambient = rgb(255, 176, 96), OutdoorAmbient = rgb(255, 190, 110),
                ColorShift_Top = rgb(255, 150, 60), ColorShift_Bottom = rgb(120, 50, 20),
                FogColor = rgb(255, 170, 90), FogStart = 50, FogEnd = 420,
            },
            atmosphere = { Density = 0.4, Offset = 0.15, Color = rgb(255, 160, 70), Decay = rgb(255, 110, 40), Glare = 0.8, Haze = 1.8 },
            clouds = { Cover = 0.5, Density = 0.55, Color = rgb(255, 200, 140) },
            correction = { Saturation = 0.35, Contrast = 0.08, Brightness = 0.02, TintColor = rgb(255, 208, 150) },
            bloom = { Intensity = 0.5, Size = 24, Threshold = 0.9 },
            sky = { StarCount = 0, CelestialBodiesShown = true },
            parts = { colors = { rgb(255, 140, 40), rgb(255, 176, 60), rgb(224, 82, 40), rgb(255, 214, 110) } },
            terrain = { ground = rgb(255, 150, 60), rock = rgb(214, 96, 40), sand = rgb(255, 200, 100), ice = rgb(255, 226, 170) },
        },
        ["Fall"] = {
            light = {
                ClockTime = 17.85, Brightness = 2.8, ExposureCompensation = 0.15,
                Ambient = rgb(255, 196, 110), OutdoorAmbient = rgb(255, 184, 96),
                ColorShift_Top = rgb(255, 170, 70), ColorShift_Bottom = rgb(120, 60, 20),
                FogColor = rgb(255, 180, 110), FogStart = 50, FogEnd = 460,
            },
            atmosphere = { Density = 0.42, Offset = 0.3, Color = rgb(255, 196, 92), Decay = rgb(255, 96, 40), Glare = 1.6, Haze = 1.7 },
            clouds = { Cover = 0.55, Density = 0.6, Color = rgb(255, 176, 90) },
            correction = { Saturation = 0.28, Contrast = 0.06, Brightness = 0.03, TintColor = rgb(255, 226, 150) },
            bloom = { Intensity = 0.9, Size = 32, Threshold = 0.8 },
            sunrays = { Intensity = 0.3, Spread = 0.85 },
            sky = { StarCount = 0, CelestialBodiesShown = true },
            parts = { colors = { rgb(232, 172, 48), rgb(255, 208, 92), rgb(196, 112, 40), rgb(150, 86, 32) } },
            terrain = { ground = rgb(214, 150, 50), rock = rgb(160, 100, 50), sand = rgb(240, 200, 110), ice = rgb(255, 236, 190) },
        },
        ["Winter"] = {
            light = {
                ClockTime = 12, Brightness = 1.7, ExposureCompensation = -0.1,
                Ambient = rgb(150, 156, 166), OutdoorAmbient = rgb(170, 176, 188),
                ColorShift_Top = rgb(190, 210, 235), ColorShift_Bottom = rgb(90, 100, 115),
                FogColor = rgb(225, 235, 248), FogStart = 45, FogEnd = 400,
            },
            atmosphere = { Density = 0.5, Offset = 0.1, Color = rgb(204, 212, 222), Decay = rgb(150, 160, 174), Glare = 0, Haze = 2.4 },
            clouds = { Cover = 0.85, Density = 0.7, Color = rgb(190, 196, 206) },
            correction = { Saturation = -0.5, Contrast = 0.06, Brightness = 0.03, TintColor = rgb(220, 230, 245) },
            bloom = { Intensity = 0.35, Size = 20, Threshold = 0.95 },
            sky = { StarCount = 0, CelestialBodiesShown = false },
            parts = { colors = { rgb(138, 142, 150), rgb(166, 170, 178), rgb(112, 116, 124) } },
            snow = { color = rgb(246, 249, 255), material = Enum.Material.Snow, minArea = 70, maxThickness = 10 },
            terrain = { ground = rgb(240, 244, 250), rock = rgb(140, 144, 152), sand = rgb(214, 218, 226), ice = rgb(250, 252, 255) },
        },
        ["Hacker"] = {
            light = {
                ClockTime = 0, Brightness = 1.3, ExposureCompensation = 0.1,
                Ambient = rgb(70, 28, 128), OutdoorAmbient = rgb(96, 40, 170),
                ColorShift_Top = rgb(150, 60, 255), ColorShift_Bottom = rgb(50, 15, 90),
                FogColor = rgb(90, 40, 150), FogStart = 35, FogEnd = 320,
            },
            atmosphere = { Density = 0.48, Offset = 0.2, Color = rgb(150, 70, 255), Decay = rgb(90, 24, 170), Glare = 0, Haze = 2.2 },
            clouds = { Cover = 0.6, Density = 0.5, Color = rgb(70, 30, 120) },
            correction = { Saturation = 0.15, Contrast = 0.18, Brightness = -0.02, TintColor = rgb(196, 146, 255) },
            bloom = { Intensity = 1, Size = 36, Threshold = 0.75 },
            sky = { StarCount = 3000, CelestialBodiesShown = false },
            parts = { colors = { rgb(30, 10, 60), rgb(70, 24, 130), rgb(120, 50, 220), rgb(176, 96, 255) } },
            neon = { color = rgb(190, 110, 255), material = Enum.Material.Neon, maxSize = 3 },
            terrain = { ground = rgb(50, 18, 92), rock = rgb(36, 14, 70), sand = rgb(90, 40, 150), ice = rgb(160, 100, 240) },
        },
    }

    local TERRAIN_CLASS = {
        Grass = "ground", LeafyGrass = "ground", Mud = "ground", Ground = "ground",
        Rock = "rock", Slate = "rock", Basalt = "rock", Cobblestone = "rock", Concrete = "rock",
        Asphalt = "rock", Pavement = "rock", Limestone = "rock", CrackedLava = "rock", WoodPlanks = "rock",
        Sand = "sand", Sandstone = "sand", Salt = "sand",
        Snow = "ice", Ice = "ice", Glacier = "ice",
    }

    local run = {
        Saved = {},
        Wanted = {},
        Made = {},
        Parts = setmetatable({}, { __mode = "k" }),
        Terrain = {},
        Queue = {},
        Conn = nil,
        Gen = 0,
        Tick = 0,
    }

    local function setProp(inst, prop, value)
        local saved = run.Saved[inst]
        if not saved then
            saved = {}
            run.Saved[inst] = saved
        end
        if saved[prop] == nil then
            local ok, current = pcall(function()
                return inst[prop]
            end)
            if ok then
                saved[prop] = { current }
            end
        end
        local wanted = run.Wanted[inst]
        if not wanted then
            wanted = {}
            run.Wanted[inst] = wanted
        end
        wanted[prop] = value
        pcall(function()
            inst[prop] = value
        end)
    end

    local function make(class, name, parent, props)
        local inst = Instance.new(class)
        inst.Name = name
        for k, v in pairs(props) do
            inst[k] = v
        end
        inst.Parent = parent
        run.Made[#run.Made + 1] = inst
        return inst
    end

    local function restoreLighting()
        for inst, props in pairs(run.Saved) do
            for prop, box in pairs(props) do
                pcall(function()
                    inst[prop] = box[1]
                end)
            end
        end
        run.Saved = {}
        run.Wanted = {}
        for _, inst in ipairs(run.Made) do
            pcall(function()
                inst:Destroy()
            end)
        end
        run.Made = {}
    end

    local function applyLighting(theme)
        for prop, value in pairs(theme.light) do
            setProp(Lighting, prop, value)
        end
        local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
        if atmosphere then
            for prop, value in pairs(theme.atmosphere) do
                setProp(atmosphere, prop, value)
            end
        else
            make("Atmosphere", "VelarianAtmosphere", Lighting, theme.atmosphere)
        end
        local terrain = Workspace.Terrain
        local clouds = terrain:FindFirstChildOfClass("Clouds")
        if clouds then
            setProp(clouds, "Enabled", true)
            for prop, value in pairs(theme.clouds) do
                setProp(clouds, prop, value)
            end
        else
            make("Clouds", "VelarianClouds", terrain, theme.clouds)
        end
        local sky = Lighting:FindFirstChildOfClass("Sky")
        if sky and theme.sky then
            for prop, value in pairs(theme.sky) do
                setProp(sky, prop, value)
            end
        end
        make("ColorCorrectionEffect", "VelarianTexCC", Lighting, theme.correction)
        make("BloomEffect", "VelarianTexBloom", Lighting, theme.bloom)
        if theme.sunrays then
            make("SunRaysEffect", "VelarianTexRays", Lighting, theme.sunrays)
        end
    end

    local function hasHumanoid(model, cache)
        local known = cache[model]
        if known == nil then
            known = model:FindFirstChildOfClass("Humanoid") ~= nil
            cache[model] = known
        end
        return known
    end

    local function isWorldPart(part, cache)
        if not part:IsA("BasePart") or part:IsA("Terrain") or part.Transparency >= 1 then
            return false
        end
        if part.Material == Enum.Material.ForceField then
            return false
        end
        if part:FindFirstAncestorOfClass("Camera") or part:FindFirstAncestorWhichIsA("BackpackItem") then
            return false
        end
        local model = part:FindFirstAncestorWhichIsA("Model")
        while model do
            if hasHumanoid(model, cache) then
                return false
            end
            model = model:FindFirstAncestorWhichIsA("Model")
        end
        return true
    end

    local function hashPos(pos)
        local x = math.floor(pos.X / 6)
        local y = math.floor(pos.Y / 6)
        local z = math.floor(pos.Z / 6)
        return math.abs(x * 73 + y * 151 + z * 197 + x * z * 31)
    end

    local function paintPart(part, theme)
        local rec = run.Parts[part]
        if not rec then
            rec = { Color = part.Color, Material = part.Material }
            if part:IsA("UnionOperation") then
                rec.UsePartColor = part.UsePartColor
            end
            run.Parts[part] = rec
        end
        local colors = theme.parts.colors
        local color = colors[hashPos(part.Position) % #colors + 1]
        local material = nil
        local size = part.Size
        local snow = theme.snow
        local neon = theme.neon
        if snow and size.X * size.Z >= snow.minArea and size.Y <= snow.maxThickness then
            color, material = snow.color, snow.material
        elseif neon and math.max(size.X, size.Y, size.Z) <= neon.maxSize then
            color, material = neon.color, neon.material
        end
        if rec.UsePartColor ~= nil then
            part.UsePartColor = true
        end
        part.Color = color
        if material and part.Material ~= Enum.Material.Glass then
            part.Material = material
        end
    end

    -- Gathers candidate parts first (no writes), then paints nearest-to-camera first so what the
    -- player is actually looking at changes within the first frame or two instead of waiting on a
    -- scan of the whole Workspace.
    local function paintAll(theme, gen, camPos)
        local cache = {}
        local list, n = {}, 0
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if gen ~= run.Gen then
                return
            end
            if inst:IsA("BasePart") and isWorldPart(inst, cache) then
                n = n + 1
                list[n] = inst
            end
            if n % 1000 == 0 then
                task.wait()
            end
        end
        table.sort(list, function(a, b)
            return (a.Position - camPos).Magnitude < (b.Position - camPos).Magnitude
        end)
        local painted = 0
        local firstChunk = math.min(n, 150)
        for i = 1, firstChunk do
            if gen ~= run.Gen then
                return
            end
            paintPart(list[i], theme)
            painted = painted + 1
        end
        for i = firstChunk + 1, n do
            if gen ~= run.Gen then
                return
            end
            paintPart(list[i], theme)
            painted = painted + 1
            if painted % 250 == 0 then
                task.wait()
            end
        end
        if gen == run.Gen then
            Library:Notify("World Texture", Tex.Name .. " applied to " .. painted .. " part(s).", 3)
        end
    end

    local function restoreParts(gen)
        local count = 0
        for part, rec in pairs(run.Parts) do
            if gen ~= run.Gen then
                return
            end
            if part.Parent then
                pcall(function()
                    part.Color = rec.Color
                    part.Material = rec.Material
                    if rec.UsePartColor ~= nil then
                        part.UsePartColor = rec.UsePartColor
                    end
                end)
            end
            run.Parts[part] = nil
            count = count + 1
            if count % 400 == 0 then
                task.wait()
            end
        end
    end

    local function paintTerrain(theme)
        local terrain = Workspace.Terrain
        for name, class in pairs(TERRAIN_CLASS) do
            local color = theme.terrain[class]
            local okEnum, material = pcall(function()
                return Enum.Material[name]
            end)
            if okEnum and material and color then
                if run.Terrain[name] == nil then
                    local okGet, current = pcall(function()
                        return terrain:GetMaterialColor(material)
                    end)
                    if okGet then
                        run.Terrain[name] = current
                    end
                end
                pcall(function()
                    terrain:SetMaterialColor(material, color)
                end)
            end
        end
    end

    local function restoreTerrain()
        local terrain = Workspace.Terrain
        for name, color in pairs(run.Terrain) do
            pcall(function()
                terrain:SetMaterialColor(Enum.Material[name], color)
            end)
        end
        run.Terrain = {}
    end

    local function queuePart(inst)
        if inst:IsA("BasePart") and #run.Queue < 4000 then
            run.Queue[#run.Queue + 1] = inst
        end
    end

    function Tex.refresh()
        run.Gen = run.Gen + 1
        local gen = run.Gen
        local theme = THEMES[Tex.Name]
        restoreLighting()
        if theme and Settings.TextureLighting then
            applyLighting(theme)
        end
        if theme and Settings.TextureTerrain then
            paintTerrain(theme)
        else
            restoreTerrain()
        end
        if theme and Settings.TextureParts then
            if not run.Conn then
                run.Conn = Workspace.DescendantAdded:Connect(queuePart)
            end
            local cam = getCamera()
            task.spawn(paintAll, theme, gen, cam and cam.CFrame.Position or Vector3.new())
        else
            if run.Conn then
                run.Conn:Disconnect()
                run.Conn = nil
            end
            run.Queue = {}
            task.spawn(restoreParts, gen)
        end
        Library.Changed()
    end

    function Tex.set(name)
        Tex.Name = THEMES[name] and name or "Off"
        Tex.refresh()
    end

    function Tex.step(dt)
        local theme = THEMES[Tex.Name]
        if not theme then
            return
        end
        if #run.Queue > 0 then
            if Settings.TextureParts then
                local cache = {}
                for _ = 1, math.min(#run.Queue, 250) do
                    local part = table.remove(run.Queue)
                    if part and part.Parent and isWorldPart(part, cache) then
                        paintPart(part, theme)
                    end
                end
            else
                run.Queue = {}
            end
        end
        run.Tick = run.Tick - dt
        if run.Tick > 0 then
            return
        end
        run.Tick = 0.25
        for inst, props in pairs(run.Wanted) do
            if inst.Parent then
                for prop, want in pairs(props) do
                    local ok, current = pcall(function()
                        return inst[prop]
                    end)
                    if ok and current ~= want then
                        local close = type(current) == "number" and type(want) == "number" and math.abs(current - want) < 1e-3
                        if not close then
                            pcall(function()
                                inst[prop] = want
                            end)
                        end
                    end
                end
            end
        end
    end

    function Tex.destroy()
        Tex.Name = "Off"
        Tex.refresh()
        if run.Conn then
            run.Conn:Disconnect()
            run.Conn = nil
        end
    end
end

local function printDiagnostics()
    local char = LocalPlayer.Character
    local rig = "no character"
    if char then
        if char:FindFirstChild("UpperTorso") then
            rig = "R15"
        elseif char:FindFirstChild("Torso") then
            rig = "R6"
        else
            rig = "custom / unknown rig"
        end
    end
    local npcCount = 0
    for _ in pairs(NpcModels) do
        npcCount = npcCount + 1
    end
    local lines = {
        "PlaceId " .. tostring(game.PlaceId) .. " | GameId " .. tostring(game.GameId),
        "Rig: " .. rig .. " | Team: " .. tostring(LocalPlayer.Team),
        "Players: " .. #Players:GetPlayers() .. " | tracked Humanoid models (incl. players): " .. npcCount,
        "Enemies seen this frame: " .. #State.Entities,
        "Drawing: " .. tostring(HAS_DRAWING) .. " | mousemoverel: " .. tostring(mousemoverel ~= nil)
            .. " | mouse1click: " .. tostring(mouse1click ~= nil) .. " | files: " .. tostring(FS.ok),
        "Logo image: " .. tostring(LOGO_IMAGE ~= nil) .. " | Touch only: " .. tostring(TOUCH_ONLY),
        "Weather: " .. Weather.Name .. " (" .. #Weather.Pool .. " particles)",
        "Texture: " .. Tex.Name .. " | Ragebot: " .. Rage.status() .. " | Desync: " .. Desync.status()
            .. " | UI animations: " .. tostring(FX.on()),
    }
    for _, l in ipairs(lines) do
        print("[Velarian] " .. l)
    end
    Library:Notify("Diagnostics", table.concat(lines, "\n"), 12)
end

local window = Library:CreateWindow({
    Title = CONFIG.Title,
    Game = CONFIG.Game,
    Version = CONFIG.Version,
    LogoImage = LOGO_IMAGE,
    MenuKey = CONFIG.MenuKey,
})

local combat = window:AddTab("Combat", ICONS.Combat)
local pageAim = combat:AddPage("Aimbot")
local cardAim = pageAim:AddCard("Aimbot", 1)
cardAim:AddToggle({ Name = "Aimbot", Flag = "AimEnabled" })
cardAim:AddDropdown({ Name = "Aim at", Flag = "AimPart", Options = { "Head", "Torso", "Root" } })
cardAim:AddDropdown({ Name = "Activation", Flag = "AimActivation", Options = { "Always", "Hold RMB", "Hold LMB" } })
cardAim:AddDropdown({ Name = "Aim method", Flag = "AimMethod", Options = { "Camera", "Mouse" } })
local cardTarget = pageAim:AddCard("Targeting", 1)
cardTarget:AddToggle({ Name = "Team check", Flag = "TeamCheck" })
cardTarget:AddToggle({ Name = "Include NPCs", Flag = "IncludeNPCs" })
local cardTune = pageAim:AddCard("Tuning", 2)
cardTune:AddSlider({ Name = "FOV", Flag = "AimFOV", Min = 20, Max = 600, Increment = 5 })
cardTune:AddSlider({ Name = "Smoothness", Flag = "AimSmooth", Min = 0, Max = 95, Increment = 1 })
cardTune:AddToggle({ Name = "Show FOV circle", Flag = "ShowFOV" })
cardTune:AddToggle({ Name = "Wall check", Flag = "WallCheck" })

local pageTrigger = combat:AddPage("Trigger")
local cardTrigger = pageTrigger:AddCard("Trigger", 1)
cardTrigger:AddToggle({ Name = "Trigger bot", Flag = "TriggerEnabled" })
cardTrigger:AddDropdown({ Name = "Fire method", Flag = "TriggerMethod", Options = { "Mouse Click", "Tool Activate" } })
local cardTiming = pageTrigger:AddCard("Timing", 2)
cardTiming:AddSlider({ Name = "Reaction delay", Flag = "TriggerDelay", Min = 0, Max = 500, Increment = 10, Suffix = " ms" })
cardTiming:AddSlider({ Name = "Fire interval", Flag = "TriggerInterval", Min = 40, Max = 500, Increment = 10, Suffix = " ms" })

do
    local pageRage = combat:AddPage("Ragebot")
    local cardRage = pageRage:AddCard("Ragebot", 1)
    cardRage:AddToggle({ Name = "Ragebot", Flag = "RageEnabled" })
    cardRage:AddDropdown({ Name = "Target", Flag = "RageTarget", Options = { "Closest", "Lowest Health", "Crosshair" } })
    cardRage:AddToggle({ Name = "Return when turned off", Flag = "RageReturn" })
    local cardSpin = pageRage:AddCard("Spin & Jitter", 1)
    cardSpin:AddToggle({ Name = "Spin", Flag = "RageSpin" })
    cardSpin:AddSlider({ Name = "Spin speed", Flag = "RageSpinSpeed", Min = 60, Max = 5000, Increment = 60, Suffix = " deg/s" })
    cardSpin:AddToggle({ Name = "Jitter", Flag = "RageJitter" })
    cardSpin:AddSlider({ Name = "Jitter amount", Flag = "RageJitterAmount", Min = 0, Max = 6, Increment = 0.1, Suffix = " st" })
    local cardTeleport = pageRage:AddCard("Teleport", 2)
    cardTeleport:AddDropdown({ Name = "Teleport to", Flag = "RagePosition", Options = { "Head", "Front", "Back", "Down", "Middle" } })
    cardTeleport:AddSlider({ Name = "Distance", Flag = "RageDistance", Min = 0, Max = 40, Increment = 1, Suffix = " st" })
    cardTeleport:AddSlider({ Name = "Height", Flag = "RageHeight", Min = -20, Max = 40, Increment = 1, Suffix = " st" })

    local pageDesync = combat:AddPage("Desync")
    local cardDesync = pageDesync:AddCard("Desync", 1)
    cardDesync:AddToggle({ Name = "Desync", Flag = "DesyncEnabled" })
    cardDesync:AddSlider({ Name = "Distance from target", Flag = "DesyncDistance", Min = 0, Max = 10, Increment = 0.5, Suffix = " st" })
    cardDesync:AddSlider({ Name = "Fire interval", Flag = "DesyncFireInterval", Min = 40, Max = 500, Increment = 10, Suffix = " ms" })
    cardDesync:AddLabel({
        Name = "desync note",
        Text = "While on: your camera stays on a frozen copy of you here, and your real hitbox stands at the closest enemy's head and fires. Turn it off to see your real character where it ended up.",
    })
end

local visuals = window:AddTab("Visuals", ICONS.Visuals)
local pageEsp = visuals:AddPage("ESP")
local cardOverlays = pageEsp:AddCard("Overlays", 1)
cardOverlays:AddToggle({ Name = "Chams", Flag = "ChamsEnabled" })
cardOverlays:AddToggle({ Name = "Chams through walls", Flag = "ChamsThroughWalls" })
cardOverlays:AddToggle({ Name = "Skeleton", Flag = "SkeletonEnabled" })
cardOverlays:AddToggle({ Name = "Health bar", Flag = "HealthEnabled" })
cardOverlays:AddToggle({ Name = "Lines", Flag = "TracersEnabled" })
cardOverlays:AddDropdown({ Name = "Lines start", Flag = "TracerOrigin", Options = { "Bottom", "Center", "Mouse" } })
local cardStyle = pageEsp:AddCard("Style", 2)
cardStyle:AddDropdown({ Name = "Color", Flag = "ESPColor", Options = ESP_COLOR_ORDER })
cardStyle:AddSlider({ Name = "Max distance", Flag = "ESPMaxDistance", Min = 100, Max = 5000, Increment = 50 })

do
    local pageTexture = visuals:AddPage("Texture")
    local cardTexture = pageTexture:AddCard("World Texture", 1)
    cardTexture:AddDropdown({ Name = "Texture", Flag = "WorldTexture", Options = Tex.Order, Callback = Tex.set })
    cardTexture:AddToggle({ Name = "Sky & lighting", Flag = "TextureLighting", Callback = Tex.refresh })
    cardTexture:AddToggle({ Name = "Recolor parts", Flag = "TextureParts", Callback = Tex.refresh })
    cardTexture:AddToggle({ Name = "Recolor terrain", Flag = "TextureTerrain", Callback = Tex.refresh })
end

local world = window:AddTab("World", ICONS.World)
local pageWeather = world:AddPage("Weather")
local cardWeather = pageWeather:AddCard("Weather", 1)
cardWeather:AddDropdown({ Name = "Weather", Flag = "Weather", Options = WEATHER_ORDER, Callback = weatherSet })
cardWeather:AddToggle({ Name = "World tint", Flag = "WeatherTint", Callback = weatherTint })
local cardParticles = pageWeather:AddCard("Particles", 2)
cardParticles:AddSlider({ Name = "Amount", Flag = "WeatherAmount", Min = 20, Max = 300, Increment = 10 })
cardParticles:AddSlider({ Name = "Speed", Flag = "WeatherSpeed", Min = 40, Max = 250, Increment = 10, Suffix = " %" })
cardParticles:AddSlider({ Name = "Wind", Flag = "WeatherWind", Min = 0, Max = 30, Increment = 1 })

local player = window:AddTab("Player", ICONS.Player)
local pageMove = player:AddPage("Movement")
local cardFly = pageMove:AddCard("Fly", 1)
cardFly:AddToggle({ Name = "Fly", Flag = "FlyEnabled" })
cardFly:AddSlider({ Name = "Fly speed", Flag = "FlySpeed", Min = 10, Max = 300, Increment = 5 })
local cardMovement = pageMove:AddCard("Movement", 2)
cardMovement:AddToggle({ Name = "Speed hack", Flag = "SpeedEnabled" })
cardMovement:AddSlider({ Name = "Speed", Flag = "SpeedValue", Min = 16, Max = 250, Increment = 2 })
cardMovement:AddDropdown({ Name = "Speed mode", Flag = "SpeedMode", Options = { "WalkSpeed", "CFrame" } })
cardMovement:AddToggle({ Name = "Infinite jump", Flag = "InfJump" })
cardMovement:AddToggle({ Name = "Noclip", Flag = "Noclip" })

local settingsTab = window:AddTab("Settings", ICONS.Settings)
local pageInterface = settingsTab:AddPage("Interface")
local cardInterface = pageInterface:AddCard("Interface", 1)
cardInterface:AddDropdown({
    Name = "Theme",
    Flag = "Theme",
    Options = Library.ThemeOrder,
    Callback = function(name)
        Library:SetTheme(name)
    end,
})
cardInterface:AddSlider({
    Name = "Window size",
    Flag = "WindowSize",
    Min = 70,
    Max = 130,
    Increment = 5,
    Suffix = " %",
    Callback = function(v)
        window:SetSizeScale(v / 100)
    end,
})
cardInterface:AddToggle({
    Name = "Floating menu button",
    Flag = "FloatingButton",
    Callback = function(v)
        window:SetFloatingButton(v)
    end,
})
cardInterface:AddToggle({
    Name = "UI animations",
    Flag = "UIAnimations",
    Callback = function()
        FX.syncAll()
    end,
})
local cardScript = pageInterface:AddCard("Script", 2)
cardScript:AddButton({ Name = "Print diagnostics", Callback = printDiagnostics })
cardScript:AddButton({
    Name = "Unload script",
    Callback = function()
        if Env.VelarianUnload then
            Env.VelarianUnload()
        end
    end,
})

local pageConfigs = settingsTab:AddPage("Configs")
local cardConfigs = pageConfigs:AddCard("Configs", 1)
local cardSaved = pageConfigs:AddCard("Saved", 2)
local cfgName = cardConfigs:AddTextbox({ Name = "Config name", Placeholder = "my config" })
local cfgList = cardSaved:AddDropdown({ Name = "Saved configs", Options = listConfigs() })

local function report(ok, msg)
    Library:Notify(ok and "Done" or "Failed", tostring(msg), 4)
end

local function refreshConfigs()
    cfgList:SetOptions(listConfigs())
end

cardConfigs:AddButton({
    Name = "Save config",
    Callback = function()
        local ok, msg = saveConfig(cfgName:Get())
        report(ok, msg)
        refreshConfigs()
    end,
})
cardSaved:AddButton({
    Name = "Load selected config",
    Callback = function()
        local ok, msg = loadConfig(cfgList:Get() or "")
        report(ok, msg)
    end,
})
cardSaved:AddButton({
    Name = "Delete selected config",
    Callback = function()
        local ok, msg = deleteConfig(cfgList:Get() or "")
        report(ok, msg)
        refreshConfigs()
    end,
})
cardSaved:AddButton({ Name = "Refresh config list", Callback = refreshConfigs })

local STATUS_FLAGS = {
    "AimEnabled", "TriggerEnabled", "ChamsEnabled", "SkeletonEnabled", "HealthEnabled",
    "TracersEnabled", "FlyEnabled", "SpeedEnabled", "InfJump", "Noclip", "RageEnabled", "DesyncEnabled",
}

Library.Changed = function()
    local active = Settings.Weather ~= "Off" or Settings.WorldTexture ~= "Off"
    for _, flag in ipairs(STATUS_FLAGS) do
        if Settings[flag] then
            active = true
            break
        end
    end
    window:SetActive(active)
end
Library.Changed()

flyPad = create("Frame", {
    Name = "FlyPad",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -18, 0.5, 0),
    Size = UDim2.fromOffset(60, 124),
    BackgroundTransparency = 1,
    Visible = false,
}, Library.Gui)

local function addPadButton(text, row, key)
    local b = create("TextButton", {
        Size = UDim2.fromOffset(60, 56),
        Position = UDim2.fromOffset(0, row * 68),
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        AutoButtonColor = false,
        BorderSizePixel = 0,
        BackgroundTransparency = 0.15,
    }, flyPad)
    bind(b, "BackgroundColor3", "Accent")
    bind(b, "TextColor3", "AccentText")
    corner(b, 12)
    b.InputBegan:Connect(function(input)
        if isPointerInput(input) then
            Fly[key] = true
        end
    end)
    b.InputEnded:Connect(function(input)
        if isPointerInput(input) then
            Fly[key] = false
        end
    end)
end
addPadButton("UP", 0, "PadUp")
addPadButton("DOWN", 1, "PadDown")

window:SetSizeScale(Settings.WindowSize / 100)
window:SetFloatingButton(Settings.FloatingButton)
window:Relayout()

local function runStep(name, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok and not State.Warned[name] then
        State.Warned[name] = true
        warn("[Velarian] " .. name .. " error: " .. tostring(err))
        Library:Notify("Error in " .. name, tostring(err), 8)
    end
end

RunService:BindToRenderStep("VelarianMain", Enum.RenderPriority.Camera.Value + 1, function(dt)
    if State.Unloaded then
        return
    end
    local cam = getCamera()
    if not cam then
        return
    end
    local ok, list = pcall(collectEntities)
    State.Entities = ok and list or {}
    runStep("aimbot", stepAimbot, cam, dt)
    runStep("trigger bot", stepTrigger, cam, dt)
    runStep("esp", stepESP, cam)
    runStep("weather", stepWeather, cam, dt)
end)

connect(RunService.Stepped, function()
    runStep("noclip", stepNoclip)
end)

connect(RunService.Heartbeat, function(dt)
    runStep("speed", stepSpeed, dt)
    runStep("fly", stepFly, dt)
    runStep("ragebot", Rage.step, dt)
    runStep("desync", Desync.step, dt)
    runStep("texture", Tex.step, dt)
end)

RunService:BindToRenderStep("VelarianRagePivot", Enum.RenderPriority.Camera.Value - 1, function()
    if State.Unloaded then
        return
    end
    runStep("ragebot camera", Rage.stepCamera)
end)

local function unload()
    if State.Unloaded then
        return
    end
    State.Unloaded = true
    pcall(function()
        RunService:UnbindFromRenderStep("VelarianMain")
    end)
    for _, c in ipairs(Connections) do
        pcall(function()
            c:Disconnect()
        end)
    end
    Connections = {}
    pcall(function()
        RunService:UnbindFromRenderStep("VelarianRagePivot")
    end)
    pcall(stopFly)
    pcall(restoreNoclip)
    pcall(restoreSpeed)
    pcall(weatherDestroy)
    pcall(Rage.stop, Settings.RageReturn)
    pcall(Desync.stop)
    pcall(Tex.destroy)
    for _, o in pairs(ESP.Objects) do
        pcall(destroyObject, o)
    end
    ESP.Objects = {}
    for _, h in pairs(ESP.Chams) do
        pcall(function()
            h:Destroy()
        end)
    end
    ESP.Chams = {}
    pcall(function()
        ESP.Folder:Destroy()
    end)
    killDrawing(State.FOVCircle)
    State.FOVCircle = nil
    Library:Destroy()
    Env.VelarianUnload = nil
end
Env.VelarianUnload = unload

Library:Notify("Velarian", "Loaded", 3)
if not HAS_DRAWING then
    Library:Notify("Drawing unavailable", "Skeleton, health bar, lines and FOV circle are off", 6)
end
