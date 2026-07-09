using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Responses
{
    public class PaymentCardResponse
    {
        public int Id { get; set; }
        public string CardNumber { get; set; } = string.Empty;

        public int UserId { get; set; }

        public int CVC { get; set; }

        public decimal StartAmount { get; set; }
        public DateTime ValidUntil { get; set; }
    }
}
