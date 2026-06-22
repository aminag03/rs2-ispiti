using eCommerce.Services.Model;
using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace eCommerce.Services.Database
{
    public class CartEventIB220188
    {
        [Key]
        public int Id { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public int UserId { get; set; }

        [ForeignKey("UserId")]
        public User User { get; set; } = null!;

        public int CartId { get; set; }

        [ForeignKey("CartId")]
        public Cart Cart { get; set; } = null!;

        public int? CartItemId { get; set; }

        [ForeignKey("CartItemId")]
        public CartItem? CartItem { get; set; }

        public EventType EventType { get; set; }
        public string? ProductName { get; set; }
        public decimal? Price { get; set; }
        public int? OldQuantity { get; set; }
        public int? NewQuantity { get; set; }
    }
}
