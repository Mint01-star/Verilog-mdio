
//============================ MODULE DESCRIPTION ==============================
//File      :   interfaces.mdio_bus
//Edition   :   ChenJian
//Operate   :   Create
//Operator  :   ChenJian
//Function  :   MDIO BUS Interface
//=============================== TIME SCALE ===================================

`timescale 1ns/100ps

//=============================== IN/OUT PORT ==================================

interface mdio_bus();

//============================= PARAMETER DEFINE ===============================

//NULL

//============================== VARIABLE DEFINE ===============================

//Mdio
wire                            phy_mdio                        ;
wire                            phy_rst                         ;
wire                            phy_mdc                         ;

//================================ MAIN DEFINE =================================

//--------------------------------- MODPORT ------------------------------------

//modport_master
modport master
    (
    inout                       phy_mdio                        ,
    output                      phy_mdc                         ,
    output                      phy_rst
    );

//modport_slave
modport slave
    (
    inout                       phy_mdio                        ,
    input                       phy_mdc
    );

//------------------------------ CLOCK BLOCK------------------------------------

//cb_master
clocking cb_master @(posedge phy_mdc);
    default                     input #1 output #0              ;
    inout                       phy_mdio                        ;
    output                      phy_mdc                         ;
    output                      phy_rst                         ;
endclocking

//cb_slave
clocking cb_slave @(negedge phy_mdc);
    default                     input #1 output #0              ;
    inout                       phy_mdio                        ;
    input                       phy_mdc                         ;
endclocking

//================================ END MODULE ==================================

endinterface
