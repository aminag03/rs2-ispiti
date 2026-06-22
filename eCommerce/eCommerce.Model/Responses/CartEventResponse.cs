using eCommerce.Services.Model;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Model.Responses
{
    public class CartEventResponse
    {
        public int Id { get; set; }
        public DateTime CreatedAt { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public int CartId { get; set; }
        public int? CartItemId { get; set; }
        public EventType EventType { get; set; }
        public string? ProductName { get; set; }
        public decimal? Price { get; set; }
        public int? OldQuantity { get; set; }
        public int? NewQuantity { get; set; }
    }
}
