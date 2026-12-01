module counter (
    input  logic       clk,
    input  logic       rst_n,   // Aktif-dusuk (0 iken sifirlar)
    input  logic       en,      // 1 iken sayar, 0 iken degerini korur
    input  logic       up_down, // 1: yukari say (+1), 0: asagi say (-1)
    output logic [3:0] count
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 4'd0;
        end else if (en) begin
            if (up_down)
                count <= count + 4'd1;
            else
                count <= count - 4'd1;
        end
    end

endmodule
