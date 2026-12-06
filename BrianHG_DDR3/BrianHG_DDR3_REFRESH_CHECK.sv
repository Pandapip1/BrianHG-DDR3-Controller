`timescale 1 ps/ 1 ps
// BrianHG_DDR3_REFRESH_CHECK.sv: test-bench monitor for the DDR3 command bus.
//
// Watches the commands at the DDR3 pins (sampled on the rising edge of CK) and checks two JESD79-3 rules:
//   * refresh: from the ZQCL that ends initialization, REF must follow the average tREFI with at most 8 REF postponed;
//   * MPR mode (MR3 A2 = 1): only RD / RDA and MRS are allowed.
// Every violation is reported with $error; the largest number of REF owed is reported at the end of the simulation.
module BrianHG_DDR3_REFRESH_CHECK #(
parameter real       tREFI_NS  = 7800.0,       // Average refresh interval in ns.
parameter int        MAX_OWED  = 8             // REF commands that may be postponed.
)(
input logic          CK,
input logic          RESET_n,
input logic          CKE,
input logic          CS_n,
input logic          RAS_n,
input logic          CAS_n,
input logic          WE_n,
input logic   [2:0]  BA,
input logic          A2
);

logic   started  = 0, mpr = 0, late = 0;
real    t_zq     = 0.0;
int     refs     = 0, owed = 0, owed_max = 0, errors = 0;

always @(posedge CK) begin
    if (!RESET_n) begin
        started <= 0; mpr <= 0; refs <= 0;
    end else if (CKE && !CS_n) begin
        if (mpr && !(!RAS_n && !CAS_n && !WE_n) && !(RAS_n && !CAS_n && WE_n) && !(RAS_n && CAS_n && WE_n)) begin
            errors++; $error("DDR3 check: command other than RD/RDA/MRS in MPR mode at %t", $time);
        end
        if (!RAS_n && !CAS_n && !WE_n && BA == 3) mpr <= A2;                     // MRS to MR3
        if (RAS_n && CAS_n && !WE_n && !started) begin started <= 1; t_zq = $realtime; end   // ZQCL
        if (!RAS_n && !CAS_n && WE_n && started) refs <= refs + 1;               // REF
    end
    if (started) begin
        owed = int'($floor(($realtime - t_zq) / (tREFI_NS * 1ns))) - refs;
        if (owed > owed_max) owed_max = owed;
        if (owed > MAX_OWED && !late) begin
            late = 1; errors++; $error("DDR3 check: more than %0d REF postponed at %t", MAX_OWED, $time);
        end
    end
end

final $display("DDR3 check: %0d REF, at most %0d owed (limit %0d), %0d errors", refs, owed_max, MAX_OWED, errors);

endmodule
