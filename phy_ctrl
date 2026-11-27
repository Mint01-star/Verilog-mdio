//===================================MODULE DESCRIPTION===================================
//FILE      :  phy_ctrl.v
//EDITION   :  2026/09/29
//OPERATE   :  Create
//OPERATOR  :  ChenJian
//FUNCTION  :  phy mdio protocol achive

//=======================================TIME SCALE=======================================

`timescale 1ns/100ps

//======================================IN/OUT PORT=======================================

module phy_ctrl
(
    //GLB
    input  wire                     clk_100M                    ,   //input module clk
    input  wire                     rst_100M                    ,   //input module async reset
    //Ctrl
    input  wire                     phy_enable                  ,   //input phy enable
    input  wire     [ 4:0]          phy_addr                    ,   //input phy enable
    //Phy_oper
    input  wire                     phy_oper_start              ,   //input phy oper start
    input  wire     [ 1:0]          phy_oper_type               ,   //input phy oper type
    input  wire     [ 4:0]          phy_oper_addr               ,   //input phy oper addr
    input  wire     [15:0]          phy_oper_wdata              ,   //input phy oper wdata
    //Phy_rd
    output reg                      phy_oper_finish             ,   //output phy oper finish
    output reg      [15:0]          phy_oper_rdata              ,   //output phy oper rdata
    //Phy_port
    output reg                      phy_rst                     ,   //output phy reset
    output reg                      phy_mdc                     ,   //output phy mdc
    output reg                      phy_mdo                     ,   //output phy mdo
    input  wire                     phy_mdi                     ,   //input phy mdi
    output reg                      phy_mdio_dir                ,   //output phy mdio dir
    //Phy_monitor
    output reg      [ 7:0]          phy_oper_cnt                    //output phy oper cnt
);

//=================================PARAMETER DEFINE=======================================

parameter       RUN_MODE            = 1'b0                      ;   //0-normal,1-sim

//==================================VARIABLE DEFINE=======================================

//pulse
reg     [15:0]                      init_cnt                    ;
reg     [ 7:0]                      pulse_cnt                   ;
//c_state
reg     [ 3:0]                      c_state                     ;
reg     [ 3:0]                      n_state                     ;
reg     [ 5:0]                      byte_cnt                    ;
parameter       ST_IDLE             = 4'b0001                   ;
parameter       ST_PRE              = 4'b0010                   ;
parameter       ST_DATA             = 4'b0100                   ;
parameter       ST_END              = 4'b1000                   ;
//data
reg     [31:0]                      tx_data_shift               ;

//=====================================MAIN DEFINE========================================

//-------------------------------GLOBLE---------------------------------
generate
if(RUN_MODE == 1'b0)
    begin       :   RUN
    //init_cnt
    always @(posedge clk_100M or posedge rst_100M)
        if(rst_100M)
            init_cnt <= 16'h0000;
        else if(!phy_enable)
            init_cnt <= 16'h0000;
        else if(init_cnt == 16'd9999)
            init_cnt <= init_cnt;
        else
            init_cnt <= init_cnt + 16'd1;
    end
else
    begin       :   SIM
    //init_cnt
    always @(posedge clk_100M or posedge rst_100M)
        if(rst_100M)
            init_cnt <= 16'h9000;
        else if(!phy_enable)
            init_cnt <= 16'h9000;
        else if(init_cnt == 16'd9999)
            init_cnt <= init_cnt;
        else
            init_cnt <= init_cnt + 16'd1;
    end
endgenerate

//pulse_cnt
always @(posedge clk_100M or posedge rst_100M)
    if(rst_100M)
        pulse_cnt <= 8'h00;
    else if(pulse_cnt == 8'd19)
        pulse_cnt <= 8'h00;
    else
        pulse_cnt <= pulse_cnt + 8'd1;

 //byte_cnt
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         byte_cnt <= 6'h00;
     else if(c_state != n_state)
         byte_cnt <= 6'h00;
     else if((pulse_cnt == 8'd19)&&(!phy_mdc))
         byte_cnt <= byte_cnt + 6'd1;
     else
         byte_cnt <= byte_cnt;

 //--------------------------------State First--------------------------------

 //c_state
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         c_state <= ST_IDLE;
     else
         c_state <= n_state;

 //--------------------------------State Second--------------------------------

 //n_state
 always @(*)
     if(rst_100M)
         n_state = ST_IDLE;
     else
         case(c_state)
             ST_IDLE:
                 if(phy_enable && phy_oper_start && phy_oper_finish)
                     n_state = ST_PRE;
                 else
                     n_state = c_state;
             ST_PRE:
                 if((byte_cnt == 6'd31)&&(pulse_cnt == 8'd19)&&(!phy_mdc))
                     n_state = ST_DATA;
                 else
                     n_state = c_state;
             ST_DATA:
                 if((byte_cnt == 6'd31)&&(pulse_cnt == 8'd19)&&(!phy_mdc))
                     n_state = ST_END;
                 else
                     n_state = c_state;
             ST_END:
                 if((pulse_cnt == 8'd19)&&(!phy_mdc))
                     n_state = ST_IDLE;
                 else
                     n_state = c_state;
             default:
                 n_state = ST_IDLE;
         endcase

 //--------------------------------State Finish--------------------------------

 //tx_data_shift
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         tx_data_shift <= 32'hffff_ffff;
     else if((c_state == ST_IDLE)&&(n_state == ST_PRE))
         tx_data_shift <= {2'b01,phy_oper_type,phy_addr,phy_oper_addr,phy_oper_type[1],1'b0,phy_oper_wdata};
     else if((c_state == ST_DATA)&&(pulse_cnt == 8'd19)&& phy_mdc)
         tx_data_shift <= {tx_data_shift[30:0],1'b1};
     else
         tx_data_shift <= tx_data_shift;

 //phy_oper_finish
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_oper_finish <= 1'b0;
     else if(!phy_enable)
         phy_oper_finish <= 1'b0;
     else if(init_cnt == 16'd9998)
         phy_oper_finish <= 1'b1;
     else if((c_state == ST_IDLE)&&(n_state == ST_PRE))
         phy_oper_finish <= 1'b0;
     else if((c_state == ST_END)&&(n_state == ST_IDLE))
         phy_oper_finish <= 1'b1;
     else
         phy_oper_finish <= phy_oper_finish;

 //Port
 //phy_rst
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_rst <= 1'b1;
     else if(init_cnt == 16'd9998)
         phy_rst <= 1'b0;
     else
         phy_rst <= 1'b1;

 //phy_mdc
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_mdc <= 1'b0;
     else if(pulse_cnt == 8'd19)
         phy_mdc <= ~phy_mdc;
     else
         phy_mdc <= phy_mdc;

 //phy_mdo
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_mdo <= 1'b0;
     else if(c_state!=ST_DATA)
         phy_mdo <= 1'b1;
     else if((c_state==ST_DATA)&&(pulse_cnt == 8'd19)&& phy_mdc)
         phy_mdo <= tx_data_shift[31];
     else
         phy_mdo <= phy_mdo;

 //phy_oper_rdata
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_oper_rdata <= 16'd0;
     else if((c_state == ST_DATA)&&(byte_cnt>=6'd16)&&(pulse_cnt == 8'd19)&& phy_mdc)
         phy_oper_rdata <= {phy_oper_rdata[14:0],phy_mdi};
     else
         phy_oper_rdata <= phy_oper_rdata;

 //phy_mdio_dir
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_mdio_dir <= 1'b1;
     else if(c_state == ST_IDLE)
         phy_mdio_dir <= 1'b1;
     else if((c_state == ST_DATA)&&(byte_cnt>=6'd14)&& phy_oper_type[1] &&(pulse_cnt == 8'd19)&& phy_mdc)
         phy_mdio_dir <= 1'b0;
     else
         phy_mdio_dir <= phy_mdio_dir;

 //Monitor
 //phy_oper_cnt
 always @(posedge clk_100M or posedge rst_100M)
     if(rst_100M)
         phy_oper_cnt <= 8'd0;
     else if((c_state == ST_END)&&(n_state == ST_IDLE))
         phy_oper_cnt <= phy_oper_cnt + 8'd1;
     else
         phy_oper_cnt <= phy_oper_cnt;

 //=======================================MODULE END======================================

 endmodule
