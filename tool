import ipaddress
import gradio as gr

# 📌 進数変換関数
def convert_base(number: str, base: int):
    try:
        num = int(number, base)
        return bin(num)[2:], oct(num)[2:], str(num), hex(num)[2:].upper()
    except ValueError:
        return "エラー", "エラー", "エラー", "エラー"

# 📌 IPv4サブネット計算関数
def subnet_calculator(ip, subnet):
    try:
        # サブネットマスクがCIDR表記なら変換
        if "/" in subnet:
            network = ipaddress.IPv4Network(f"{ip}{subnet}", strict=False)
        else:
            network = ipaddress.IPv4Network(f"{ip}/{subnet}", strict=False)

        # 計算結果
        nw = str(network.network_address)  # ネットワークアドレス
        bc = str(network.broadcast_address)  # ブロードキャストアドレス
        first = str(network.network_address + 1)  # 最初の使用可能アドレス
        last = str(network.broadcast_address - 1)  # 最後の使用可能アドレス
        ok = f"{first} - {last}"  # 使用可能アドレス範囲
        subnet_mask_dec = str(network.netmask)  # 10進数表記
        subnet_mask_bin = ".".join(f"{int(octet):08b}" for octet in map(int, subnet_mask_dec.split(".")))  # 2進数表記
        cidr = f"/{network.prefixlen}"  # CIDR表記
        
        return nw, bc, ok, subnet_mask_dec, subnet_mask_bin, cidr

    except Exception:
        return "エラー", "エラー", "エラー", "エラー", "エラー", "エラー"

# 📌 Gradio UI
with gr.Blocks(title="進数変換 & IPv4サブネット計算") as demo:
    gr.Markdown("## 🌐 進数変換 & IPv4サブネット計算ツール")
    gr.Markdown("進数変換ツールとサブネット計算ツールをタブで切り替えて利用できます。")

    with gr.Tabs():
        # 進数変換タブ
        with gr.Tab("🔢 進数変換"):
            gr.Markdown("### 進数変換ツール")
            input_number = gr.Textbox(label="数値を入力")
            input_base = gr.Radio(choices=[2, 8, 10, 16], label="入力する進数", value=10)
            output_bin = gr.Textbox(label="2進数", interactive=False)
            output_oct = gr.Textbox(label="8進数", interactive=False)
            output_dec = gr.Textbox(label="10進数", interactive=False)
            output_hex = gr.Textbox(label="16進数", interactive=False)
            btn_convert = gr.Button("変換")
            btn_convert.click(convert_base, inputs=[input_number, input_base], outputs=[output_bin, output_oct, output_dec, output_hex])

        # サブネット計算タブ
        with gr.Tab("🌍 IPv4サブネット計算"):
            gr.Markdown("### IPv4サブネット計算ツール")
            ip_input = gr.Textbox(label="IPv4アドレスを入力 (例: 192.168.1.10)")
            subnet_input = gr.Textbox(label="サブネットマスク or CIDR (例: 255.255.255.0 or /24)")
            output_nw = gr.Textbox(label="NW (ネットワークアドレス)", interactive=False)
            output_bc = gr.Textbox(label="BC (ブロードキャストアドレス)", interactive=False)
            output_ok = gr.Textbox(label="OK (使用可能アドレス範囲)", interactive=False)
            output_sub_dec = gr.Textbox(label="sub(10) (サブネットマスク 10進数)", interactive=False)
            output_sub_bin = gr.Textbox(label="sub(2) (サブネットマスク 2進数)", interactive=False)
            output_cidr = gr.Textbox(label="CIDR表記", interactive=False)
            btn_calculate = gr.Button("計算")
            btn_calculate.click(subnet_calculator, inputs=[ip_input, subnet_input], 
                                outputs=[output_nw, output_bc, output_ok, output_sub_dec, output_sub_bin, output_cidr])

    # 参考リンク
    gr.Markdown("## 📚 参考リンク")
    gr.Markdown("[Subnet Calculator](https://www.ahref.org/subnet.php) | [Number Conversion Tool](https://hogehoge.tk/tool/number.html)")

# 🚀 アプリ起動
demo.launch(share=True)
