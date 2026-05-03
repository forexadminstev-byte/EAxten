//+------------------------------------------------------------------+
//|                                              Advanced_EA_v4.mq4  |
//|                                  Copyright 2026, Steve           |
//|                                  Version 4.1.9                   |
//+------------------------------------------------------------------+
#property copyright "Steve"
#property version   "4.1.9"
#property strict

//--- INPUT PARAMETERS
input double Lots = 0.1;              // Trading Volume
input int StopLoss = 500;             // Stop Loss in points
input int TakeProfit = 1000;          // Take Profit in points
input int FastMA = 10;                // Fast Moving Average period
input int SlowMA = 50;                // Slow Moving Average period
input int MagicNumber = 123456;       // Unique ID for the EA

//--- GLOBAL VARIABLES
int ticket;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   // Check if we already have an open position for this EA
   if(OrdersTotal() > 0) 
   {
      for(int i=OrdersTotal()-1; i>=0; i--)
      {
         if(OrderSelect(i, SELECT_BY_POS, MODE_TRADES))
            if(OrderMagicNumber() == MagicNumber) return; // Exit if trade exists
      }
   }

   // Calculate Moving Averages
   double fastMA_curr = iMA(NULL, 0, FastMA, 0, MODE_SMA, PRICE_CLOSE, 0);
   double fastMA_prev = iMA(NULL, 0, FastMA, 0, MODE_SMA, PRICE_CLOSE, 1);
   double slowMA_curr = iMA(NULL, 0, SlowMA, 0, MODE_SMA, PRICE_CLOSE, 0);
   double slowMA_prev = iMA(NULL, 0, SlowMA, 0, MODE_SMA, PRICE_CLOSE, 1);

   // BUY LOGIC: Fast MA crosses ABOVE Slow MA
   if(fastMA_prev < slowMA_prev && fastMA_curr > slowMA_curr)
   {
      ticket = OrderSend(Symbol(), OP_BUY, Lots, Ask, 3, 
                         Ask - StopLoss * Point, 
                         Ask + TakeProfit * Point, 
                         "EA v4.1.9 Buy", MagicNumber, 0, clrBlue);
   }

   // SELL LOGIC: Fast MA crosses BELOW Slow MA
   if(fastMA_prev > slowMA_prev && fastMA_curr < slowMA_curr)
   {
      ticket = OrderSend(Symbol(), OP_SELL, Lots, Bid, 3, 
                         Bid + StopLoss * Point, 
                         Bid - TakeProfit * Point, 
                         "EA v4.1.9 Sell", MagicNumber, 0, clrRed);
   }
}
