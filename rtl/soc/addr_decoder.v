// File: rtl/soc/addr_decoder.v
// Description: The external Address Decoder module in Verilog. It acts as a
//              combinational router for directing writes to either the RAM
//              or the MMIO, and which of the two should the CPU read data from.
//              Takes in the 32-bit address and 4-bit write strobe from the CPU,
//              32-bit read data from both the RAM and the MMIO, and outputs 1-bit
//              write-enabled signals for both the RAM and MMIO, and the chosen
//              32-bit read data directed to back to the CPU.
module addr_decoder(
    input wire [31:0] addr,
    input wire [3:0] wstrb,
    input wire [31:0] ram_rdata,
    input wire [31:0] mmio_rdata,
    output wire ram_we,
    output wire mmio_we,
    output wire [31:0] cpu_rdata
);
    wire write_lsb;
    wire write_msb;
    wire is_write;

    or_gate write_check_lsb (
        .a(wstrb[0]),
        .b(wstrb[1]),
        .out(write_lsb)
    );

    or_gate write_check_msb (
        .a(wstrb[2]),
        .b(wstrb[3]),
        .out(write_msb)
    );

    or_gate write_check (
        .a(write_lsb),
        .b(write_msb),
        .out(is_write)
    );

    wire [17:0] upper_18;
    wire [3:0] upper_4;

    assign upper_18 = addr[31:14];
    assign upper_4[3:1] = addr[31:29];

    not_gate inv_bit_28 (
        .in(addr[28]),
        .out(upper_4[0])
    );

    wire is_ram;
    wire is_mmio;

    nor32way_gate is_ram_check (
        .in({upper_18, 14'b0}),
        .out(is_ram)
    );

    nor32way_gate is_mmio_check (
        .in({upper_4, 28'b0}),
        .out(is_mmio)
    );

    and_gate ram_we_check (
        .a(is_ram),
        .b(is_write),
        .out(ram_we)
    );

    and_gate mmio_we_check (
        .a(is_mmio),
        .b(is_write),
        .out(mmio_we)
    );

    mux32_gate cpu_rdata_which (
        .a(ram_rdata),
        .b(mmio_rdata),
        .sel(is_mmio),
        .out(cpu_rdata)
    );
endmodule